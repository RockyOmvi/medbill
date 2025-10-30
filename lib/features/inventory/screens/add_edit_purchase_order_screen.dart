import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbill/core/widgets/app_text_field.dart';
import 'package:medbill/core/widgets/app_button.dart';
import '../../../core/widgets/app_dropdown.dart';
import 'package:medbill/core/theme/app_theme.dart';
import 'package:medbill/features/inventory/providers/purchase_order_provider.dart';
import 'package:medbill/features/inventory/providers/supplier_provider.dart';
import 'package:medbill/features/inventory/models/purchase_order.dart';
import 'package:medbill/features/inventory/models/supplier.dart';
import 'package:intl/intl.dart';

class AddEditPurchaseOrderScreen extends ConsumerStatefulWidget {
  final PurchaseOrder? order;

  const AddEditPurchaseOrderScreen({
    super.key,
    this.order,
  });

  @override
  ConsumerState<AddEditPurchaseOrderScreen> createState() =>
      _AddEditPurchaseOrderScreenState();
}

class _AddEditPurchaseOrderScreenState
    extends ConsumerState<AddEditPurchaseOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _invoiceController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _orderDate = DateTime.now();
  DateTime? _deliveryDate;
  String _status = 'pending';
  Supplier? _selectedSupplier;
  List<PurchaseOrderItem> _items = [];
  bool _isProcessing = false;

  final _orderStatuses = ['pending', 'delivered', 'cancelled'];

  @override
  void initState() {
    super.initState();
    if (widget.order != null) {
      _invoiceController.text = widget.order!.invoiceNumber ?? '';
      _notesController.text = widget.order!.notes ?? '';
      _orderDate = widget.order!.orderDate;
      _deliveryDate = widget.order!.deliveryDate;
      _status = widget.order!.status;
      _selectedSupplier = widget.order!.supplier;
      _items = List.from(widget.order!.items);
    }
  }

  @override
  void dispose() {
    _invoiceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context,
    DateTime? initialDate,
    void Function(DateTime) onSelect,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onSelect(picked);
    }
  }

  double _calculateTotal() {
    return _items.fold(0, (total, item) => total + item.totalPrice);
  }

  Future<void> _savePurchaseOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSupplier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a supplier'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final order = PurchaseOrder(
        id: widget.order?.id ?? 0,
        orderDate: _orderDate,
        supplier: _selectedSupplier!,
        items: _items,
        totalAmount: _calculateTotal(),
        invoiceNumber: _invoiceController.text.isEmpty
            ? null
            : _invoiceController.text,
        deliveryDate: _deliveryDate,
        status: _status,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (widget.order == null) {
        await ref.read(purchaseOrderProviderProvider.notifier).addPurchaseOrder(order);
      } else {
        await ref.read(purchaseOrderProviderProvider.notifier).updatePurchaseOrder(order);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.order == null
                  ? 'Purchase order created successfully'
                  : 'Purchase order updated successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.order == null ? 'New Purchase Order' : 'Edit Order'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                children: [
                  Text('Order Information', style: theme.titleMedium),
                  const SizedBox(height: AppTheme.spacing16),
                  Consumer(
                    builder: (context, ref, _) {
                      final suppliers = ref.watch(supplierProviderProvider);
                      return suppliers.when(
                        data: (suppliers) => AppDropdown<Supplier>(
                          value: _selectedSupplier,
                          labelText: 'Select Supplier',
                          items: suppliers
                              .where((s) => s.isActive)
                              .map((supplier) => DropdownMenuItem(
                                    value: supplier,
                                    child: Text(supplier.name),
                                  ))
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _selectedSupplier = value),
                        ),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (_, __) =>
                            const Text('Error loading suppliers'),
                      );
                    },
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Order Date'),
                          subtitle: Text(
                            DateFormat('dd/MM/yyyy').format(_orderDate),
                          ),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: () => _selectDate(
                            context,
                            _orderDate,
                            (date) => setState(() => _orderDate = date),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Delivery Date'),
                          subtitle: Text(
                            _deliveryDate != null
                                ? DateFormat('dd/MM/yyyy').format(_deliveryDate!)
                                : 'Not Set',
                          ),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: () => _selectDate(
                            context,
                            _deliveryDate ?? _orderDate,
                            (date) => setState(() => _deliveryDate = date),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  AppTextField(
                    controller: _invoiceController,
                    labelText: 'Invoice Number',
                  ),
                  const SizedBox(height: AppTheme.spacing16),
                  AppDropdown<String>(
                    value: _status,
                    labelText: 'Order Status',
                    items: _orderStatuses
                        .map((status) => DropdownMenuItem(
                              value: status,
                              child: Text(status[0].toUpperCase() +
                                  status.substring(1)),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _status = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppTheme.spacing24),
                  Text('Notes', style: theme.titleMedium),
                  const SizedBox(height: AppTheme.spacing16),
                  AppTextField(
                    controller: _notesController,
                    labelText: 'Additional Notes',
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppTheme.spacing16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: AppButton(
                  label: widget.order == null ? 'Create Order' : 'Update Order',
                  onPressed: _isProcessing ? null : _savePurchaseOrder,
                  isLoading: _isProcessing,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
