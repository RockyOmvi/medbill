import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:medbill/features/inventory/models/medicine.dart';

part 'stock_adjustment.freezed.dart';
part 'stock_adjustment.g.dart';

@freezed
class StockAdjustment with _$StockAdjustment {
  const factory StockAdjustment({
    required int id,
    required Medicine medicine,
    required DateTime date,
    required int quantity,
    required String type, // 'addition' or 'reduction'
    required String reason,
    String? notes,
    String? authorizedBy,
    @Default({}) Map<String, dynamic> additionalDetails,
  }) = _StockAdjustment;

  factory StockAdjustment.fromJson(Map<String, dynamic> json) =>
      _$StockAdjustmentFromJson(json);
}