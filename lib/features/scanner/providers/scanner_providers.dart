import 'package:flutter_riverpod/flutter_riverpod.dart';

// Mock providers for scanner functionality
final billAnalysisProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, imagePath) async {
  // Mock analysis result
  return {
    'bill_details': {
      'bill_date': DateTime.now().toIso8601String(),
      'total_amount': 100.0,
      'adjusted_amount': null,
      'adjustment_note': null,
      'bill_number': 'BILL001',
    },
    'is_distributor_bill': false,
    'store_details': {},
    'patient_name': 'John Doe',
    'distributor_name': null,
  };
});

final billValidationProvider = FutureProvider.family<String, Map<String, dynamic>>((ref, analysis) async {
  // Mock validation result
  return 'Bill analysis looks good';
});

final currentStoreProvider = FutureProvider<Store?>((ref) async {
  // Mock store - in real app, this would fetch from database
  return Store(
    id: 1,
    name: 'Test Store',
    address: 'Test Address',
    phone: '1234567890',
    themeColor: '#2196F3',
    currencySymbol: '₹',
  );
});

// Mock Store class for the provider
class Store {
  final int? id;
  final String name;
  final String address;
  final String phone;
  final String themeColor;
  final String currencySymbol;

  Store({
    this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.themeColor,
    required this.currencySymbol,
  });
}
