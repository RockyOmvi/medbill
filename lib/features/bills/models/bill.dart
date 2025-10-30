import 'package:medbill/features/inventory/models/inventory_item.dart';

class Bill {
  final int? id;
  final String type;
  final DateTime date;
  final String? patientName;
  final String? patientPhone;
  final double totalAmount;
  final double? adjustedAmount;
  final String? adjustmentNote;
  final String? imagePath;
  final String? rawContent;
  final Map<String, dynamic>? analysis;
  final String? paymentStatus;
  final String? paymentMethod;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int storeId;
  final List<InventoryItem> items;

  Bill({
    this.id,
    required this.type,
    required this.date,
    this.patientName,
    this.patientPhone,
    required this.totalAmount,
    this.adjustedAmount,
    this.adjustmentNote,
    this.imagePath,
    this.rawContent,
    this.analysis,
    this.paymentStatus = 'pending',
    this.paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.storeId,
    this.items = const [],
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Bill copyWith({
    int? id,
    String? type,
    DateTime? date,
    String? patientName,
    String? patientPhone,
    double? totalAmount,
    double? adjustedAmount,
    String? adjustmentNote,
    String? imagePath,
    String? rawContent,
    Map<String, dynamic>? analysis,
    String? paymentStatus,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? storeId,
    List<InventoryItem>? items,
  }) {
    return Bill(
      id: id ?? this.id,
      type: type ?? this.type,
      date: date ?? this.date,
      patientName: patientName ?? this.patientName,
      patientPhone: patientPhone ?? this.patientPhone,
      totalAmount: totalAmount ?? this.totalAmount,
      adjustedAmount: adjustedAmount ?? this.adjustedAmount,
      adjustmentNote: adjustmentNote ?? this.adjustmentNote,
      imagePath: imagePath ?? this.imagePath,
      rawContent: rawContent ?? this.rawContent,
      analysis: analysis ?? this.analysis,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      storeId: storeId ?? this.storeId,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'date': date.toIso8601String(),
      'patient_name': patientName,
      'patient_phone': patientPhone,
      'total_amount': totalAmount,
      'adjusted_amount': adjustedAmount,
      'adjustment_note': adjustmentNote,
      'image_path': imagePath,
      'raw_content': rawContent,
      'analysis': analysis,
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'store_id': storeId,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'] as int?,
      type: json['type'] as String,
      date: DateTime.parse(json['date'] as String),
      patientName: json['patient_name'] as String?,
      patientPhone: json['patient_phone'] as String?,
      totalAmount: json['total_amount'] as double,
      adjustedAmount: json['adjusted_amount'] as double?,
      adjustmentNote: json['adjustment_note'] as String?,
      imagePath: json['image_path'] as String?,
      rawContent: json['raw_content'] as String?,
      analysis: json['analysis'] as Map<String, dynamic>?,
      paymentStatus: json['payment_status'] as String?,
      paymentMethod: json['payment_method'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      storeId: json['store_id'] as int,
      items: (json['items'] as List<dynamic>?)
              ?.map((item) => InventoryItem.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}