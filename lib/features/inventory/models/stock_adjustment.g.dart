// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_adjustment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$StockAdjustmentImpl _$$StockAdjustmentImplFromJson(
        Map<String, dynamic> json) =>
    _$StockAdjustmentImpl(
      id: (json['id'] as num).toInt(),
      medicine: Medicine.fromJson(json['medicine'] as Map<String, dynamic>),
      date: DateTime.parse(json['date'] as String),
      quantity: (json['quantity'] as num).toInt(),
      type: json['type'] as String,
      reason: json['reason'] as String,
      notes: json['notes'] as String?,
      authorizedBy: json['authorizedBy'] as String?,
      additionalDetails:
          json['additionalDetails'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$$StockAdjustmentImplToJson(
        _$StockAdjustmentImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'medicine': instance.medicine,
      'date': instance.date.toIso8601String(),
      'quantity': instance.quantity,
      'type': instance.type,
      'reason': instance.reason,
      'notes': instance.notes,
      'authorizedBy': instance.authorizedBy,
      'additionalDetails': instance.additionalDetails,
    };
