import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/supplier_provider.dart';
import '../models/supplier.dart';
import 'add_edit_supplier_screen.dart';
import '../widgets/supplier_list_item.dart';

class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Supplier> _getFilteredSuppliers(List<Supplier> suppliers) {
    return suppliers.where((supplier) {
      if (!_showInactive && !supplier.isActive) return false;

      if (_searchQuery.isEmpty) return true;

      final query = _searchQuery.toLowerCase();
      return supplier.name.toLowerCase().contains(query) ||
          (supplier.contactPerson?.toLowerCase().contains(query) ?? false) ||
          supplier.phone.contains(query) ||
          (supplier.email?.toLowerCase().contains(query) ?? false) ||
          (supplier.gstNumber?.toLowerCase() == query) ||
          (supplier.dlNumber?.toLowerCase() == query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suppliers'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.visibility_outlined,
              color: _showInactive ? AppTheme.primaryBlue : null,
            ),
            onPressed: () {
              setState(() => _showInactive = !_showInactive);
            },
            tooltip: 'Show Inactive Suppliers',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacing16),
            child: AppTextField(
              controller: _searchController,
              hintText: 'Search suppliers...',
              prefixIcon: Icons.search,
              suffixIcon: _searchQuery.isNotEmpty ? Icons.clear : null,
              onChanged: (value) => setState(() => _searchQuery = value),
              onSuffixIconTap: _searchQuery.isNotEmpty ? () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              } : null,
            ),
          ),
          Expanded(
            child: ref.watch(supplierProviderProvider).when(
                  data: (suppliers) {
                    final filteredSuppliers = _getFilteredSuppliers(suppliers);

                    if (filteredSuppliers.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: AppTheme.spacing16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No suppliers found'
                                  : 'No suppliers added yet',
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
                      itemCount: filteredSuppliers.length,
                      itemBuilder: (context, index) {
                        final supplier = filteredSuppliers[index];
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppTheme.spacing16,
                          ),
                          child: SupplierListItem(
                            supplier: supplier,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddEditSupplierScreen(
                                  supplier: supplier,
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
                          onPressed: () => ref.refresh(supplierProviderProvider),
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
            builder: (context) => const AddEditSupplierScreen(),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}