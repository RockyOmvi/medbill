import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/purchase_order_provider.dart';
import '../models/purchase_order.dart';
import '../widgets/purchase_order_list_item.dart';
import '../widgets/purchase_order_filter_sheet.dart';
import 'add_edit_purchase_order_screen.dart';
import 'package:intl/intl.dart';

class PurchaseOrdersScreen extends ConsumerStatefulWidget {
  const PurchaseOrdersScreen({super.key});

  @override
  ConsumerState<PurchaseOrdersScreen> createState() => _PurchaseOrdersScreenState();
}

class _PurchaseOrdersScreenState extends ConsumerState<PurchaseOrdersScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedStatus = '';
  DateTime? _startDate;
  DateTime? _endDate;
  int? _supplierId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => PurchaseOrderFilterSheet(
        selectedStatus: _selectedStatus,
        startDate: _startDate,
        endDate: _endDate,
        supplierId: _supplierId,
        onApplyFilters: (status, start, end, supplier) {
          setState(() {
            _selectedStatus = status;
            _startDate = start;
            _endDate = end;
            _supplierId = supplier;
          });
        },
      ),
    );
  }

  List<PurchaseOrder> _getFilteredOrders(List<PurchaseOrder> orders) {
    return orders.where((order) {
      // Apply search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!(order.invoiceNumber?.toLowerCase().contains(query) ?? false) &&
            !order.supplier.name.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Apply status filter
      if (_selectedStatus.isNotEmpty &&
          order.status != _selectedStatus) {
        return false;
      }

      // Apply date range filter
      if (_startDate != null && order.orderDate.isBefore(_startDate!)) {
        return false;
      }
      if (_endDate != null && order.orderDate.isAfter(_endDate!)) {
        return false;
      }

      // Apply supplier filter
      if (_supplierId != null && order.supplier.id != _supplierId) {
        return false;
      }

      return true;
    }).toList();
  }

  String _getActiveFiltersText() {
    final filters = <String>[];

    if (_selectedStatus.isNotEmpty) {
      filters.add('Status: ${_selectedStatus[0].toUpperCase()}${_selectedStatus.substring(1)}');
    }

    if (_startDate != null || _endDate != null) {
      final dateFormat = DateFormat('dd/MM/yyyy');
      final dateRange = '${_startDate != null ? dateFormat.format(_startDate!) : 'Any'} - '
          '${_endDate != null ? dateFormat.format(_endDate!) : 'Any'}';
      filters.add('Date: $dateRange');
    }

    if (filters.isEmpty) return '';
    return filters.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: Column(
              children: [
                AppTextField(
                  controller: _searchController,
                  hintText: 'Search orders...',
                  prefixIcon: Icons.search,
                  suffixIcon: _searchQuery.isNotEmpty ? Icons.clear : null,
                  onSuffixIconTap: _searchQuery.isNotEmpty ? () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  } : null,
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                if (_getActiveFiltersText().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppTheme.spacing8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _getActiveFiltersText(),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedStatus = '';
                              _startDate = null;
                              _endDate = null;
                              _supplierId = null;
                            });
                          },
                          child: const Text('Clear All'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ref.watch(purchaseOrderProviderProvider).when(
                  data: (orders) {
                    final filteredOrders = _getFilteredOrders(orders);

                    if (filteredOrders.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.shopping_cart_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: AppTheme.spacing16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No orders found'
                                  : 'No purchase orders yet',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(AppTheme.spacing16),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTheme.spacing16,
                          ),
                          child: PurchaseOrderListItem(
                            order: order,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddEditPurchaseOrderScreen(
                                  order: order,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                        Text(
                          'Error: $error',
                          style: AppTheme.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppTheme.spacing16),
                        TextButton(
                          onPressed: () => ref.refresh(purchaseOrderProviderProvider),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AddEditPurchaseOrderScreen(),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}