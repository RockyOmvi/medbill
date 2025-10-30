import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/domain/models/bill.dart';
import '../../../shared/data/repositories/bill_repository.dart';

final billRepositoryProvider = Provider((ref) => BillRepository());

final billsProvider = StateNotifierProvider.family<BillsNotifier, AsyncValue<List<Bill>>, BillType>((ref, type) {
  final repository = ref.watch(billRepositoryProvider);
  return BillsNotifier(repository, type);
});

class BillsNotifier extends StateNotifier<AsyncValue<List<Bill>>> {
  final BillRepository _repository;
  final BillType _type;
  String? _searchQuery;
  DateTime? _startDate;
  DateTime? _endDate;

  BillsNotifier(this._repository, this._type) : super(const AsyncValue.loading()) {
    loadBills();
  }

  Future<void> loadBills() async {
    try {
      state = const AsyncValue.loading();
      final bills = await _repository.getBills(
        type: _type,
        search: _searchQuery,
        startDate: _startDate,
        endDate: _endDate,
      );
      state = AsyncValue.data(bills);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addBill(Bill bill) async {
    try {
      await _repository.createBill(bill);
      loadBills();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateBill(Bill bill) async {
    try {
      await _repository.updateBill(bill);
      loadBills();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteBill(int id) async {
    try {
      await _repository.deleteBill(id, _type);
      loadBills();
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  void setFilters({String? searchQuery, DateTime? startDate, DateTime? endDate}) {
    _searchQuery = searchQuery;
    _startDate = startDate;
    _endDate = endDate;
    loadBills();
  }
}

final billStatisticsProvider = FutureProvider.family<Map<String, dynamic>, BillStatisticsParams>((ref, params) async {
  final repository = ref.watch(billRepositoryProvider);
  return repository.getBillStatistics(
    type: params.type,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

class BillStatisticsParams {
  final BillType type;
  final DateTime startDate;
  final DateTime endDate;

  BillStatisticsParams({
    required this.type,
    required this.startDate,
    required this.endDate,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BillStatisticsParams &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          startDate == other.startDate &&
          endDate == other.endDate;

  @override
  int get hashCode => type.hashCode ^ startDate.hashCode ^ endDate.hashCode;
}