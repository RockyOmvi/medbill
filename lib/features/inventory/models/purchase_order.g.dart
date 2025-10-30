// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PurchaseOrderImpl _$$PurchaseOrderImplFromJson(Map<String, dynamic> json) =>
    _$PurchaseOrderImpl(
      id: (json['id'] as num).toInt(),
      orderDate: DateTime.parse(json['orderDate'] as String),
      supplier: Supplier.fromJson(json['supplier'] as Map<String, dynamic>),
      items: (json['items'] as List<dynamic>)
          .map((e) => PurchaseOrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      invoiceNumber: json['invoiceNumber'] as String?,
      deliveryDate: json['deliveryDate'] == null
          ? null
          : DateTime.parse(json['deliveryDate'] as String),
      status: json['status'] as String? ?? 'pending',
      notes: json['notes'] as String?,
      paymentTerms: json['paymentTerms'] as String?,
      paymentStatus: json['paymentStatus'] as String?,
      paymentDate: json['paymentDate'] == null
          ? null
          : DateTime.parse(json['paymentDate'] as String),
      paymentReference: json['paymentReference'] as String?,
    );

Map<String, dynamic> _$$PurchaseOrderImplToJson(_$PurchaseOrderImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderDate': instance.orderDate.toIso8601String(),
      'supplier': instance.supplier,
      'items': instance.items,
      'totalAmount': instance.totalAmount,
      'invoiceNumber': instance.invoiceNumber,
      'deliveryDate': instance.deliveryDate?.toIso8601String(),
      'status': instance.status,
      'notes': instance.notes,
      'paymentTerms': instance.paymentTerms,
      'paymentStatus': instance.paymentStatus,
      'paymentDate': instance.paymentDate?.toIso8601String(),
      'paymentReference': instance.paymentReference,
    };

_$PurchaseOrderItemImpl _$$PurchaseOrderItemImplFromJson(
        Map<String, dynamic> json) =>
    _$PurchaseOrderItemImpl(
      medicine: Medicine.fromJson(json['medicine'] as Map<String, dynamic>),
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      batchNumber: json['batchNumber'] as String?,
      expiryDate: json['expiryDate'] == null
          ? null
          : DateTime.parse(json['expiryDate'] as String),
      manufactureDate: json['manufactureDate'] == null
          ? null
          : DateTime.parse(json['manufactureDate'] as String),
      mrp: (json['mrp'] as num?)?.toDouble(),
      discount: (json['discount'] as num?)?.toDouble(),
      tax: (json['tax'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$$PurchaseOrderItemImplToJson(
        _$PurchaseOrderItemImpl instance) =>
    <String, dynamic>{
      'medicine': instance.medicine,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice,
      'totalPrice': instance.totalPrice,
      'batchNumber': instance.batchNumber,
      'expiryDate': instance.expiryDate?.toIso8601String(),
      'manufactureDate': instance.manufactureDate?.toIso8601String(),
      'mrp': instance.mrp,
      'discount': instance.discount,
      'tax': instance.tax,
      'notes': instance.notes,
    };
