import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:medbill/features/inventory/models/supplier.dart';
import 'package:medbill/features/inventory/repositories/supplier_repository.dart';

part 'supplier_provider.g.dart';

@Riverpod(keepAlive: true)
class SupplierProvider extends _$SupplierProvider {
  late final SupplierRepository _repository;

  @override
  FutureOr<List<Supplier>> build() {
    _repository = ref.read(supplierRepositoryProvider);
    return _fetchSuppliers();
  }

  Future<List<Supplier>> _fetchSuppliers() async {
    try {
      return await _repository.getAllSuppliers();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return [];
    }
  }

  Future<void> addSupplier(Supplier supplier) async {
    try {
      await _repository.addSupplier(supplier);
      await _refreshSuppliers();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateSupplier(Supplier supplier) async {
    try {
      await _repository.updateSupplier(supplier);
      await _refreshSuppliers();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteSupplier(int id) async {
    try {
      await _repository.deleteSupplier(id);
      await _refreshSuppliers();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> _refreshSuppliers() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _fetchSuppliers());
  }

  List<Supplier> searchSuppliers(String query) {
    if (query.isEmpty) return state.value ?? [];
    
    query = query.toLowerCase();
    return state.value?.where((supplier) {
      return supplier.name.toLowerCase().contains(query) ||
          (supplier.contactPerson?.toLowerCase().contains(query) ?? false) ||
          supplier.phone.contains(query) ||
          (supplier.email?.toLowerCase().contains(query) ?? false) ||
          (supplier.gstNumber?.toLowerCase() == query) ||
          (supplier.dlNumber?.toLowerCase() == query);
    }).toList() ?? [];
  }
}