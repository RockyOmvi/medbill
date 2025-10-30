import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/supplier_provider.dart';
import '../models/supplier.dart';

class AddEditSupplierScreen extends ConsumerStatefulWidget {
  final Supplier? supplier;

  const AddEditSupplierScreen({
    super.key,
    this.supplier,
  });

  @override
  ConsumerState<AddEditSupplierScreen> createState() =>
      _AddEditSupplierScreenState();
}

class _AddEditSupplierScreenState extends ConsumerState<AddEditSupplierScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactPersonController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _gstNumberController = TextEditingController();
  final _dlNumberController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _panNumberController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isActive = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    if (widget.supplier != null) {
      _nameController.text = widget.supplier!.name;
      _contactPersonController.text = widget.supplier!.contactPerson ?? '';
      _phoneController.text = widget.supplier!.phone;
      _emailController.text = widget.supplier!.email ?? '';
      _addressController.text = widget.supplier!.address;
      _gstNumberController.text = widget.supplier!.gstNumber ?? '';
      _dlNumberController.text = widget.supplier!.dlNumber ?? '';
      _bankNameController.text = widget.supplier!.bankName ?? '';
      _accountNumberController.text = widget.supplier!.accountNumber ?? '';
      _ifscCodeController.text = widget.supplier!.ifscCode ?? '';
      _panNumberController.text = widget.supplier!.panNumber ?? '';
      _notesController.text = widget.supplier!.notes ?? '';
      _isActive = widget.supplier!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactPersonController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _gstNumberController.dispose();
    _dlNumberController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _ifscCodeController.dispose();
    _panNumberController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveSupplier() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    try {
      final supplier = Supplier(
        id: widget.supplier?.id ?? 0,
        name: _nameController.text,
        contactPerson: _contactPersonController.text,
        phone: _phoneController.text,
        email: _emailController.text.isEmpty ? null : _emailController.text,
        address: _addressController.text,
        gstNumber:
            _gstNumberController.text.isEmpty ? null : _gstNumberController.text,
        dlNumber:
            _dlNumberController.text.isEmpty ? null : _dlNumberController.text,
        bankName:
            _bankNameController.text.isEmpty ? null : _bankNameController.text,
        accountNumber: _accountNumberController.text.isEmpty
            ? null
            : _accountNumberController.text,
        ifscCode:
            _ifscCodeController.text.isEmpty ? null : _ifscCodeController.text,
        panNumber:
            _panNumberController.text.isEmpty ? null : _panNumberController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        isActive: _isActive,
      );

      if (widget.supplier == null) {
        await ref.read(supplierProviderProvider.notifier).addSupplier(supplier);
      } else {
        await ref.read(supplierProviderProvider.notifier).updateSupplier(supplier);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.supplier == null
                  ? 'Supplier added successfully'
                  : 'Supplier updated successfully',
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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.supplier == null ? 'Add Supplier' : 'Edit Supplier'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.spacing16),
          children: [
            Text('Basic Information', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
                controller: _nameController,
                labelText: 'Supplier Name',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter supplier name';
                  }
                  return null;
                },
              ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
                controller: _contactPersonController,
                labelText: 'Contact Person',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contact person name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTheme.spacing16),
              AppTextField(
                controller: _phoneController,
                labelText: 'Phone Number',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _emailController,
              labelText: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (!value.contains('@') || !value.contains('.')) {
                    return 'Please enter a valid email';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _addressController,
              labelText: 'Address',
              maxLines: 3,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter address';
                }
                return null;
              },
            ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Business Information', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _gstNumberController,
              labelText: 'GST Number',
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _dlNumberController,
              labelText: 'Drug License Number',
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _panNumberController,
              labelText: 'PAN Number',
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Bank Details', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _bankNameController,
              labelText: 'Bank Name',
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _accountNumberController,
              labelText: 'Account Number',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _ifscCodeController,
              labelText: 'IFSC Code',
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: AppTheme.spacing24),
            Text('Additional Information', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppTheme.spacing16),
            AppTextField(
              controller: _notesController,
              labelText: 'Notes',
              maxLines: 3,
            ),
            const SizedBox(height: AppTheme.spacing16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active'),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
            const SizedBox(height: AppTheme.spacing24),
            AppButton(
              label: widget.supplier == null ? 'Add Supplier' : 'Update Supplier',
              onPressed: _isProcessing ? null : _saveSupplier,
              isLoading: _isProcessing,
            ),
          ],
        ),
      ),
    );
  }
}