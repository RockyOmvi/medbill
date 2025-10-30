import 'package:flutter/foundation.dart';

enum BillType { patient, distributor }

@immutable
class Bill {
  final String id;
  final String storeId;
  final DateTime date;
  final String customerName;
  final String customerPhone;
  final String doctorName;
  final List<BillItem> items;
  final double totalAmount;
  final double tax;
  final double discount;
  final double netAmount;
  final BillType type;
  final String? prescriptionImagePath;
  final String? notes;

  const Bill({
    required this.id,
    required this.storeId,
    required this.date,
    required this.customerName,
    required this.customerPhone,
    required this.doctorName,
    required this.items,
    required this.totalAmount,
    required this.tax,
    required this.discount,
    required this.netAmount,
    required this.type,
    this.prescriptionImagePath,
    this.notes,
  });

  Bill copyWith({
    String? id,
    String? storeId,
    DateTime? date,
    String? customerName,
    String? customerPhone,
    String? doctorName,
    List<BillItem>? items,
    double? totalAmount,
    double? tax,
    double? discount,
    double? netAmount,
    BillType? type,
    String? prescriptionImagePath,
    String? notes,
  }) {
    return Bill(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      date: date ?? this.date,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      doctorName: doctorName ?? this.doctorName,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      netAmount: netAmount ?? this.netAmount,
      type: type ?? this.type,
      prescriptionImagePath: prescriptionImagePath ?? this.prescriptionImagePath,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'storeId': storeId,
      'date': date.toIso8601String(),
      'customerName': customerName,
      'customerPhone': customerPhone,
      'doctorName': doctorName,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'tax': tax,
      'discount': discount,
      'netAmount': netAmount,
      'type': type.name,
      'prescriptionImagePath': prescriptionImagePath,
      'notes': notes,
    };
  }

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'] as String,
      storeId: json['storeId'] as String,
      date: DateTime.parse(json['date'] as String),
      customerName: json['customerName'] as String,
      customerPhone: json['customerPhone'] as String,
      doctorName: json['doctorName'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => BillItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: json['totalAmount'] as double,
      tax: json['tax'] as double,
      discount: json['discount'] as double,
      netAmount: json['netAmount'] as double,
      type: BillType.values.firstWhere(
        (type) => type.name == json['type'],
      ),
      prescriptionImagePath: json['prescriptionImagePath'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

class BillItem {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final double amount;

  const BillItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      'amount': amount,
    };
  }

  factory BillItem.fromJson(Map<String, dynamic> json) {
    return BillItem(
      id: json['id'] as String,
      name: json['name'] as String,
      price: json['price'] as double,
      quantity: json['quantity'] as int,
      amount: json['amount'] as double,
    );
  }
}