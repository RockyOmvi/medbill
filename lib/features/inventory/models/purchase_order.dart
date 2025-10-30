import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:medbill/features/inventory/models/medicine.dart';
import 'package:medbill/features/inventory/models/supplier.dart';

part 'purchase_order.freezed.dart';
part 'purchase_order.g.dart';

@freezed
class PurchaseOrder with _$PurchaseOrder {
  const factory PurchaseOrder({
    required int id,
    required DateTime orderDate,
    required Supplier supplier,
    required List<PurchaseOrderItem> items,
    required double totalAmount,
    String? invoiceNumber,
    DateTime? deliveryDate,
    @Default('pending') String status,
    String? notes,
    String? paymentTerms,
    String? paymentStatus,
    DateTime? paymentDate,
    String? paymentReference,
  }) = _PurchaseOrder;

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderFromJson(json);
}

@freezed
class PurchaseOrderItem with _$PurchaseOrderItem {
  const factory PurchaseOrderItem({
    required Medicine medicine,
    required int quantity,
    required double unitPrice,
    required double totalPrice,
    String? batchNumber,
    DateTime? expiryDate,
    DateTime? manufactureDate,
    double? mrp,
    double? discount,
    double? tax,
    String? notes,
  }) = _PurchaseOrderItem;

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderItemFromJson(json);
}