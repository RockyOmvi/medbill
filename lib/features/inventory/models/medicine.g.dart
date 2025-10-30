// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'medicine.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MedicineImpl _$$MedicineImplFromJson(Map<String, dynamic> json) =>
    _$MedicineImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      manufacturer: json['manufacturer'] as String,
      mrp: (json['mrp'] as num).toDouble(),
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      currentStock: (json['currentStock'] as num).toInt(),
      minStockLevel: (json['minStockLevel'] as num).toInt(),
      batchNumber: json['batchNumber'] as String,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      manufactureDate: DateTime.parse(json['manufactureDate'] as String),
      description: json['description'] as String?,
      category: json['category'] as String?,
      composition: json['composition'] as String?,
      hsnCode: json['hsnCode'] as String?,
      isPrescriptionRequired: json['isPrescriptionRequired'] as bool? ?? false,
      packSize: json['packSize'] as String?,
      unit: json['unit'] as String?,
      location: json['location'] as String?,
      barcode: json['barcode'] as String?,
      lastRestockDate: json['lastRestockDate'] == null
          ? null
          : DateTime.parse(json['lastRestockDate'] as String),
      lastSaleDate: json['lastSaleDate'] == null
          ? null
          : DateTime.parse(json['lastSaleDate'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$$MedicineImplToJson(_$MedicineImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'manufacturer': instance.manufacturer,
      'mrp': instance.mrp,
      'purchasePrice': instance.purchasePrice,
      'sellingPrice': instance.sellingPrice,
      'currentStock': instance.currentStock,
      'minStockLevel': instance.minStockLevel,
      'batchNumber': instance.batchNumber,
      'expiryDate': instance.expiryDate.toIso8601String(),
      'manufactureDate': instance.manufactureDate.toIso8601String(),
      'description': instance.description,
      'category': instance.category,
      'composition': instance.composition,
      'hsnCode': instance.hsnCode,
      'isPrescriptionRequired': instance.isPrescriptionRequired,
      'packSize': instance.packSize,
      'unit': instance.unit,
      'location': instance.location,
      'barcode': instance.barcode,
      'lastRestockDate': instance.lastRestockDate?.toIso8601String(),
      'lastSaleDate': instance.lastSaleDate?.toIso8601String(),
      'isActive': instance.isActive,
    };
