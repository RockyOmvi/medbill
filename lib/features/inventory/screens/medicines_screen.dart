import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/medicine_provider.dart';
import '../models/medicine.dart';
import 'add_edit_medicine_screen.dart';
import '../widgets/medicine_list_item.dart';
import '../widgets/inventory_filter_sheet.dart';

class MedicinesScreen extends ConsumerStatefulWidget {
  const MedicinesScreen({super.key});

  @override
  ConsumerState<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends ConsumerState<MedicinesScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = '';
  bool _showLowStock = false;
  bool _showExpiring = false;
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => InventoryFilterSheet(
        selectedCategory: _selectedCategory,
        showLowStock: _showLowStock,
        showExpiring: _showExpiring,
        showInactive: _showInactive,
        onApplyFilters: (category, lowStock, expiring, inactive) {
          setState(() {
            _selectedCategory = category;
            _showLowStock = lowStock;
            _showExpiring = expiring;
            _showInactive = inactive;
          });
        },
      ),
    );
  }

  List<Medicine> _getFilteredMedicines(List<Medicine> medicines) {
    return medicines.where((medicine) {
      // Apply search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!medicine.name.toLowerCase().contains(query) &&
            !medicine.manufacturer.toLowerCase().contains(query) &&
            !(medicine.composition?.toLowerCase().contains(query) ?? false)) {
          return false;
        }
      }

      // Apply category filter
      if (_selectedCategory.isNotEmpty &&
          medicine.category != _selectedCategory) {
        return false;
      }

      // Apply low stock filter
      if (_showLowStock &&
          medicine.currentStock > medicine.minStockLevel) {
        return false;
      }

      // Apply expiring filter
      if (_showExpiring) {
        final expiryThreshold = DateTime.now().add(const Duration(days: 90));
        if (medicine.expiryDate.isAfter(expiryThreshold)) {
          return false;
        }
      }

      // Apply active/inactive filter
      if (!_showInactive && !medicine.isActive) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicines'),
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
                  hintText: 'Search medicines...',
                  prefixIcon: Icons.search,
                  suffixIcon: _searchQuery.isNotEmpty
                      ? Icons.clear
                      : null,
                  onSuffixIconTap: _searchQuery.isNotEmpty
                      ? () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          }
                      : null,
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
                if (_selectedCategory.isNotEmpty ||
                    _showLowStock ||
                    _showExpiring ||
                    _showInactive)
                  Padding(
                    padding: const EdgeInsets.only(top: AppTheme.spacing8),
                    child: Row(
                      children: [
                        if (_selectedCategory.isNotEmpty)
                          Padding(
                            padding:
                                const EdgeInsets.only(right: AppTheme.spacing8),
                            child: Chip(
                              label: Text(_selectedCategory),
                              onDeleted: () =>
                                  setState(() => _selectedCategory = ''),
                            ),
                          ),
                        if (_showLowStock)
                          Padding(
                            padding:
                                const EdgeInsets.only(right: AppTheme.spacing8),
                            child: Chip(
                              label: const Text('Low Stock'),
                              onDeleted: () =>
                                  setState(() => _showLowStock = false),
                            ),
                          ),
                        if (_showExpiring)
                          Padding(
                            padding:
                                const EdgeInsets.only(right: AppTheme.spacing8),
                            child: Chip(
                              label: const Text('Expiring Soon'),
                              onDeleted: () =>
                                  setState(() => _showExpiring = false),
                            ),
                          ),
                        if (_showInactive)
                          Chip(
                            label: const Text('Inactive'),
                            onDeleted: () =>
                                setState(() => _showInactive = false),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ref.watch(medicineProviderProvider).when(
                  data: (medicines) {
                    final filteredMedicines = _getFilteredMedicines(medicines);

                    if (filteredMedicines.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.medication_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: AppTheme.spacing16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No medicines found'
                                  : 'No medicines added yet',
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
                      itemCount: filteredMedicines.length,
                      itemBuilder: (context, index) {
                        final medicine = filteredMedicines[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTheme.spacing16,
                          ),
                          child: MedicineListItem(
                            medicine: medicine,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddEditMedicineScreen(
                                  medicine: medicine,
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
                          onPressed: () => ref.refresh(medicineProviderProvider),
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
            builder: (context) => const AddEditMedicineScreen(),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}