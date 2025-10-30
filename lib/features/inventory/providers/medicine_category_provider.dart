import 'package:flutter_riverpod/flutter_riverpod.dart';

final medicineCategoriesProvider = Provider<List<String>>((ref) {
  return [
    'Analgesics',
    'Antibiotics',
    'Antacids',
    'Antihistamines',
    'Antipyretics',
    'Vitamins',
  ];
});