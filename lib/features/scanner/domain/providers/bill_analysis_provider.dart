import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/bill_analysis_service.dart';

final billAnalysisServiceProvider = Provider((ref) => BillAnalysisService());

final billAnalysisProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, imagePath) async {
  final service = ref.watch(billAnalysisServiceProvider);
  return service.analyzeBill(imagePath);
});

final billValidationProvider = FutureProvider.family<String, Map<String, dynamic>>((ref, analysis) async {
  final service = ref.watch(billAnalysisServiceProvider);
  return service.validateBillContent(analysis);
});