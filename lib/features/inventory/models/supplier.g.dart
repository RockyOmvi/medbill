// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplier.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SupplierImpl _$$SupplierImplFromJson(Map<String, dynamic> json) =>
    _$SupplierImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      contactPerson: json['contactPerson'] as String?,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      address: json['address'] as String,
      gstNumber: json['gstNumber'] as String?,
      dlNumber: json['dlNumber'] as String?,
      bankName: json['bankName'] as String?,
      accountNumber: json['accountNumber'] as String?,
      ifscCode: json['ifscCode'] as String?,
      panNumber: json['panNumber'] as String?,
      notes: json['notes'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      lastOrderDate: json['lastOrderDate'] == null
          ? null
          : DateTime.parse(json['lastOrderDate'] as String),
      additionalDetails:
          json['additionalDetails'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$$SupplierImplToJson(_$SupplierImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'contactPerson': instance.contactPerson,
      'phone': instance.phone,
      'email': instance.email,
      'address': instance.address,
      'gstNumber': instance.gstNumber,
      'dlNumber': instance.dlNumber,
      'bankName': instance.bankName,
      'accountNumber': instance.accountNumber,
      'ifscCode': instance.ifscCode,
      'panNumber': instance.panNumber,
      'notes': instance.notes,
      'isActive': instance.isActive,
      'lastOrderDate': instance.lastOrderDate?.toIso8601String(),
      'additionalDetails': instance.additionalDetails,
    };
