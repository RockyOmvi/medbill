import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/foundation.dart';

part 'medicine.freezed.dart';
part 'medicine.g.dart';

@freezed
class Medicine with _$Medicine {
  const factory Medicine({
    required int id,
    required String name,
    required String manufacturer,
    required double mrp,
    required double purchasePrice,
    required double sellingPrice,
    required int currentStock,
    required int minStockLevel,
    required String batchNumber,
    required DateTime expiryDate,
    required DateTime manufactureDate,
    String? description,
    String? category,
    String? composition,
    String? hsnCode,
    @Default(false) bool isPrescriptionRequired,
    String? packSize,
    String? unit,
    String? location,
    String? barcode,
    DateTime? lastRestockDate,
    DateTime? lastSaleDate,
    @Default(true) bool isActive,
  }) = _Medicine;

  factory Medicine.fromJson(Map<String, dynamic> json) => _$MedicineFromJson(json);
}