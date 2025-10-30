class Bill {
  final int? id;
  final int storeId;
  final String? billNumber;
  final DateTime date;
  final double totalAmount;
  final double? adjustedAmount;
  final String? adjustmentNote;
  final String? imagePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final BillType type;
  final String? patientName;
  final String? patientPhone;
  final String? distributorName;
  final String? paymentStatus;
  final String? paymentMethod;
  final Map<String, dynamic>? analysis;
  final List<BillItem> items;

  Bill({
    this.id,
    required this.storeId,
    this.billNumber,
    required this.date,
    required this.totalAmount,
    this.adjustedAmount,
    this.adjustmentNote,
    this.imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.type,
    this.patientName,
    this.patientPhone,
    this.distributorName,
    this.paymentStatus = 'pending',
    this.paymentMethod,
    this.analysis,
    this.items = const [],
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'store_id': storeId,
      'bill_number': billNumber,
      'bill_date': date.toIso8601String(),
      'total_amount': totalAmount,
      'adjusted_amount': adjustedAmount,
      'adjustment_note': adjustmentNote,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'patient_phone': patientPhone,
      'analysis': analysis,
      'items': items.map((item) => item.toJson()).toList(),
      if (type == BillType.patient) 'patient_name': patientName,
      if (type == BillType.distributor) 'distributor_name': distributorName,
    };
  }

  factory Bill.fromMap(Map<String, dynamic> map, BillType type) {
    return Bill(
      id: map['id'] as int?,
      storeId: map['store_id'] as int,
      billNumber: map['bill_number'] as String?,
      date: DateTime.parse(map['bill_date'] as String),
      totalAmount: map['total_amount'] as double,
      adjustedAmount: map['adjusted_amount'] as double?,
      adjustmentNote: map['adjustment_note'] as String?,
      imagePath: map['image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      type: type,
      patientName:
          type == BillType.patient ? map['patient_name'] as String? : null,
      distributorName: type == BillType.distributor
          ? map['distributor_name'] as String?
          : null,
      paymentStatus: map['payment_status'] as String?,
      paymentMethod: map['payment_method'] as String?,
      patientPhone: map['patient_phone'] as String?,
      analysis: map['analysis'] as Map<String, dynamic>?,
      items: (map['items'] as List<dynamic>?)
          ?.map((item) => BillItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Bill copyWith({
    int? id,
    int? storeId,
    String? billNumber,
    DateTime? date,
    double? totalAmount,
    double? adjustedAmount,
    String? adjustmentNote,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
    BillType? type,
    String? patientName,
    String? distributorName,
    String? paymentStatus,
    String? paymentMethod,
    String? patientPhone,
    Map<String, dynamic>? analysis,
    List<BillItem>? items,
  }) {
    return Bill(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      billNumber: billNumber ?? this.billNumber,
      date: date ?? this.date,
      totalAmount: totalAmount ?? this.totalAmount,
      adjustedAmount: adjustedAmount ?? this.adjustedAmount,
      adjustmentNote: adjustmentNote ?? this.adjustmentNote,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      type: type ?? this.type,
      patientName: patientName ?? this.patientName,
      distributorName: distributorName ?? this.distributorName,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      patientPhone: patientPhone ?? this.patientPhone,
      analysis: analysis ?? this.analysis,
      items: items ?? this.items,
    );
  }
}

enum BillType { 
  patient, 
  distributor;
  
  @override
  String toString() => name;
  
  String toUpperCase() => name.toUpperCase();
}

class BillItem {
  final String id;
  final String name;
  final String? medicine;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? batchNumber;
  final DateTime? expiryDate;

  const BillItem({
    required this.id,
    required this.name,
    this.medicine,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.batchNumber,
    this.expiryDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'medicine': medicine,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'batchNumber': batchNumber,
      'expiryDate': expiryDate?.toIso8601String(),
    };
  }

  factory BillItem.fromJson(Map<String, dynamic> json) {
    return BillItem(
      id: json['id'] as String,
      name: json['name'] as String,
      medicine: json['medicine'] as String?,
      quantity: json['quantity'] as int,
      unitPrice: json['unitPrice'] as double,
      totalPrice: json['totalPrice'] as double,
      batchNumber: json['batchNumber'] as String?,
      expiryDate: json['expiryDate'] != null 
          ? DateTime.parse(json['expiryDate'] as String)
          : null,
    );
  }
}
