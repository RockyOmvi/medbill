import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:medbill/features/inventory/models/medicine.dart';
import 'package:medbill/features/inventory/repositories/medicine_repository.dart';

part 'medicine_provider.g.dart';

@Riverpod(keepAlive: true)
class MedicineProvider extends _$MedicineProvider {
  late final MedicineRepository _repository;

  @override
  FutureOr<List<Medicine>> build() {
    _repository = ref.read(medicineRepositoryProvider);
    return _fetchMedicines();
  }

  Future<List<Medicine>> _fetchMedicines() async {
    try {
      return await _repository.getAllMedicines();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return [];
    }
  }

  Future<void> addMedicine(Medicine medicine) async {
    try {
      await _repository.addMedicine(medicine);
      await _refreshMedicines();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateMedicine(Medicine medicine) async {
    try {
      await _repository.updateMedicine(medicine);
      await _refreshMedicines();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteMedicine(int id) async {
    try {
      await _repository.deleteMedicine(id);
      await _refreshMedicines();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateStock(int id, int quantity, {bool isAddition = true}) async {
    try {
      final medicine = state.value?.firstWhere((m) => m.id == id);
      if (medicine != null) {
        final newStock = isAddition
            ? medicine.currentStock + quantity
            : medicine.currentStock - quantity;
        
        final updatedMedicine = medicine.copyWith(currentStock: newStock);
        await updateMedicine(updatedMedicine);
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> _refreshMedicines() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _fetchMedicines());
  }

  List<Medicine> searchMedicines(String query) {
    if (query.isEmpty) return state.value ?? [];
    
    query = query.toLowerCase();
    return state.value?.where((medicine) {
      return medicine.name.toLowerCase().contains(query) ||
          medicine.manufacturer.toLowerCase().contains(query) ||
          (medicine.composition?.toLowerCase().contains(query) ?? false) ||
          (medicine.barcode?.toLowerCase() == query);
    }).toList() ?? [];
  }

  List<Medicine> getLowStockMedicines() {
    return state.value?.where((medicine) {
      return medicine.currentStock <= medicine.minStockLevel;
    }).toList() ?? [];
  }

  List<Medicine> getExpiringMedicines({required int withinDays}) {
    final cutoffDate = DateTime.now().add(Duration(days: withinDays));
    return state.value?.where((medicine) {
      return medicine.expiryDate.isBefore(cutoffDate);
    }).toList() ?? [];
  }
}