import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/bill.dart';

final billsProvider = StateNotifierProvider.family<BillsNotifier, List<Bill>, BillType>(
  (ref, type) => BillsNotifier(type),
);

class BillsNotifier extends StateNotifier<List<Bill>> {
  final BillType type;

  BillsNotifier(this.type) : super([]);

  void addBill(Bill bill) {
    state = [...state, bill];
  }

  void updateBill(Bill bill) {
    state = [
      for (final existingBill in state)
        if (existingBill.id == bill.id) bill else existingBill
    ];
  }

  void deleteBill(String id) {
    state = state.where((bill) => bill.id != id).toList();
  }
}

class BillStatisticsParams {
  final DateTime startDate;
  final DateTime endDate;
  final BillType type;

  BillStatisticsParams({
    required this.startDate,
    required this.endDate,
    required this.type,
  });
}

final billStatisticsProvider = Provider.family<BillStatistics, BillStatisticsParams>(
  (ref, params) {
    final bills = ref.watch(billsProvider(params.type));
    final filteredBills = bills.where((bill) {
      return bill.date.isAfter(params.startDate) && 
             bill.date.isBefore(params.endDate);
    }).toList();

    return BillStatistics(
      totalBills: filteredBills.length,
      totalAmount: filteredBills.fold(0, (sum, bill) => sum + bill.totalAmount),
      totalTax: filteredBills.fold(0, (sum, bill) => sum + bill.tax),
      totalDiscount: filteredBills.fold(0, (sum, bill) => sum + bill.discount),
      totalNetAmount: filteredBills.fold(0, (sum, bill) => sum + bill.netAmount),
    );
  },
);

class BillStatistics {
  final int totalBills;
  final double totalAmount;
  final double totalTax;
  final double totalDiscount;
  final double totalNetAmount;

  BillStatistics({
    required this.totalBills,
    required this.totalAmount,
    required this.totalTax,
    required this.totalDiscount,
    required this.totalNetAmount,
  });
}

final currentStoreProvider = StateProvider<String>((ref) => '');

final billAnalysisProvider = StateNotifierProvider<BillAnalysisNotifier, AsyncValue<Map<String, dynamic>>>((ref) {
  return BillAnalysisNotifier();
});

class BillAnalysisNotifier extends StateNotifier<AsyncValue<Map<String, dynamic>>> {
  BillAnalysisNotifier() : super(const AsyncValue.loading());

  Future<void> analyzeBill(Map<String, dynamic> data, String imagePath) async {
    state = const AsyncValue.loading();
    try {
      // Implement bill analysis logic here
      state = AsyncValue.data({'success': true, 'data': data});
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final billValidationProvider = StateNotifierProvider<BillValidationNotifier, AsyncValue<bool>>((ref) {
  return BillValidationNotifier();
});

class BillValidationNotifier extends StateNotifier<AsyncValue<bool>> {
  BillValidationNotifier() : super(const AsyncValue.data(true));

  Future<void> validateBill(Map<String, dynamic> data) async {
    state = const AsyncValue.loading();
    try {
      // Implement bill validation logic here
      state = const AsyncValue.data(true);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}