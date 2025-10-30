import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/bills_provider.dart';
import '../../../shared/domain/models/bill.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddBillScreen extends ConsumerStatefulWidget {
  const AddBillScreen({super.key});

  @override
  ConsumerState<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends ConsumerState<AddBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _patientPhoneController = TextEditingController();
  final _totalAmountController = TextEditingController();
  final _adjustmentNoteController = TextEditingController();

  BillType _selectedType = BillType.patient;
  String _selectedPaymentStatus = 'pending';
  final DateTime _selectedDate = DateTime.now();
  File? _selectedImage;
  bool _isLoading = false;
  bool _isProcessing = false;

  @override
  void dispose() {
    _patientNameController.dispose();
    _patientPhoneController.dispose();
    _totalAmountController.dispose();
    _adjustmentNoteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _isProcessing = true;
      });

      // Process image and extract bill data
      try {
        // Bill processing logic will be implemented here
        await Future.delayed(const Duration(seconds: 2)); // Simulated processing
        
        setState(() {
          _isProcessing = false;
          // Set extracted data
          _totalAmountController.text = '1000.00'; // Example data
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to process bill image'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _saveBill() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final bill = Bill(
        storeId: 1, // Store ID will be retrieved from current store provider
        type: _selectedType,
        date: _selectedDate,
        patientName: _patientNameController.text,
        patientPhone: _patientPhoneController.text,
        totalAmount: double.parse(_totalAmountController.text),
        adjustmentNote: _adjustmentNoteController.text.isEmpty
            ? null
            : _adjustmentNoteController.text,
        imagePath: _selectedImage?.path,
        paymentStatus: _selectedPaymentStatus,
      );

      await ref.read(billsProvider.notifier).addBill(bill);

      if (mounted) {
        context.pop();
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
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Bill'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacing16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scan Bill',
                      style: AppTheme.titleLarge,
                    ),
                    const SizedBox(height: AppTheme.spacing16),
                    if (_selectedImage == null)
                      Center(
                        child: InkWell(
                          onTap: _isProcessing ? null : _pickImage,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.camera_alt,
                                  size: 48,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(height: AppTheme.spacing8),
                                Text(
                                  'Tap to scan bill',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.file(
                            _selectedImage!,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                          if (_isProcessing)
                            Container(
                              color: Colors.black54,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacing16),
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spacing16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bill Details',
                        style: AppTheme.titleLarge,
                      ),
                      const SizedBox(height: AppTheme.spacing16),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<BillType>(
                              initialValue: _selectedType,
                              decoration: AppTheme.inputDecoration(
                                labelText: 'Bill Type',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: BillType.patient,
                                  child: Text('Patient'),
                                ),
                                DropdownMenuItem(
                                  value: BillType.distributor,
                                  child: Text('Distributor'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _selectedType = value!);
                              },
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacing16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedPaymentStatus,
                              decoration: AppTheme.inputDecoration(
                                labelText: 'Payment Status',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'pending',
                                  child: Text('Pending'),
                                ),
                                DropdownMenuItem(
                                  value: 'paid',
                                  child: Text('Paid'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _selectedPaymentStatus = value!);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacing16),
                      AppTextField(
                        controller: _patientNameController,
                        labelText: 'Patient Name',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter patient name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppTheme.spacing16),
                      AppTextField(
                        controller: _patientPhoneController,
                        labelText: 'Patient Phone',
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: AppTheme.spacing16),
                      AppTextField(
                        controller: _totalAmountController,
                        labelText: 'Total Amount',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter total amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid amount';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppTheme.spacing16),
                      AppTextField(
                        controller: _adjustmentNoteController,
                        labelText: 'Adjustment Note',
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppTheme.spacing24),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Cancel',
                              isOutlined: true,
                              onPressed: () => context.pop(),
                            ),
                          ),
                          const SizedBox(width: AppTheme.spacing16),
                          Expanded(
                            child: AppButton(
                              label: 'Save Bill',
                              onPressed: _saveBill,
                              isLoading: _isLoading,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}