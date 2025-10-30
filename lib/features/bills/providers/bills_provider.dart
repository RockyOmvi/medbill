import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:medbill/core/services/db_service.dart';
import 'package:medbill/shared/domain/models/bill.dart';

final billsProvider = StateNotifierProvider<BillsNotifier, AsyncValue<List<Bill>>>((ref) {
  return BillsNotifier(
    ref.watch(databaseServiceProvider),
  );
});

class BillsNotifier extends StateNotifier<AsyncValue<List<Bill>>> {
  final DatabaseService _dbService;

  BillsNotifier(
    this._dbService,
  ) : super(const AsyncValue.loading()) {
    loadBills();
  }

  Future<void> loadBills() async {
    try {
      state = const AsyncValue.loading();
      final bills = await _dbService.getBills();
      state = AsyncValue.data(bills);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addBill(Bill bill) async {
    try {
      state = const AsyncValue.loading();
      await _dbService.addBill(bill);
      await loadBills();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateBill(Bill bill) async {
    try {
      state = const AsyncValue.loading();
      await _dbService.updateBill(bill);
      await loadBills();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteBill(int id) async {
    try {
      state = const AsyncValue.loading();
      await _dbService.deleteBill(id);
      await loadBills();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<List<Bill>> searchBills(String query) async {
    try {
      final bills = await _dbService.searchBills(query);
      return bills;
    } catch (e) {
      throw Exception('Failed to search bills: $e');
    }
  }

  Future<List<Bill>> filterBills(BillType type, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final bills = await _dbService.filterBills(
        type,
        startDate: startDate,
        endDate: endDate,
      );
      return bills;
    } catch (e) {
      throw Exception('Failed to filter bills: $e');
    }
  }

  Future<Map<String, dynamic>> getBillStatistics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      if (startDate == null || endDate == null) {
        throw Exception('Start date and end date are required');
      }
      final bills = await _dbService.getBillsInRange(startDate, endDate);
      // Simple statistics calculation
      final totalAmount = bills.fold<double>(0, (sum, bill) => sum + bill.totalAmount);
      return {
        'totalAmount': totalAmount,
        'billCount': bills.length,
        'averageAmount': bills.isNotEmpty ? totalAmount / bills.length : 0,
      };
    } catch (e) {
      throw Exception('Failed to get bill statistics: $e');
    }
  }
}