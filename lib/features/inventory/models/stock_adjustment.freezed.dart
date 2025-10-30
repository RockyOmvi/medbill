// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stock_adjustment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

StockAdjustment _$StockAdjustmentFromJson(Map<String, dynamic> json) {
  return _StockAdjustment.fromJson(json);
}

/// @nodoc
mixin _$StockAdjustment {
  int get id => throw _privateConstructorUsedError;
  Medicine get medicine => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  String get type =>
      throw _privateConstructorUsedError; // 'addition' or 'reduction'
  String get reason => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  String? get authorizedBy => throw _privateConstructorUsedError;
  Map<String, dynamic> get additionalDetails =>
      throw _privateConstructorUsedError;

  /// Serializes this StockAdjustment to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StockAdjustment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StockAdjustmentCopyWith<StockAdjustment> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StockAdjustmentCopyWith<$Res> {
  factory $StockAdjustmentCopyWith(
          StockAdjustment value, $Res Function(StockAdjustment) then) =
      _$StockAdjustmentCopyWithImpl<$Res, StockAdjustment>;
  @useResult
  $Res call(
      {int id,
      Medicine medicine,
      DateTime date,
      int quantity,
      String type,
      String reason,
      String? notes,
      String? authorizedBy,
      Map<String, dynamic> additionalDetails});

  $MedicineCopyWith<$Res> get medicine;
}

/// @nodoc
class _$StockAdjustmentCopyWithImpl<$Res, $Val extends StockAdjustment>
    implements $StockAdjustmentCopyWith<$Res> {
  _$StockAdjustmentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StockAdjustment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? medicine = null,
    Object? date = null,
    Object? quantity = null,
    Object? type = null,
    Object? reason = null,
    Object? notes = freezed,
    Object? authorizedBy = freezed,
    Object? additionalDetails = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      medicine: null == medicine
          ? _value.medicine
          : medicine // ignore: cast_nullable_to_non_nullable
              as Medicine,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      reason: null == reason
          ? _value.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      authorizedBy: freezed == authorizedBy
          ? _value.authorizedBy
          : authorizedBy // ignore: cast_nullable_to_non_nullable
              as String?,
      additionalDetails: null == additionalDetails
          ? _value.additionalDetails
          : additionalDetails // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ) as $Val);
  }

  /// Create a copy of StockAdjustment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MedicineCopyWith<$Res> get medicine {
    return $MedicineCopyWith<$Res>(_value.medicine, (value) {
      return _then(_value.copyWith(medicine: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$StockAdjustmentImplCopyWith<$Res>
    implements $StockAdjustmentCopyWith<$Res> {
  factory _$$StockAdjustmentImplCopyWith(_$StockAdjustmentImpl value,
          $Res Function(_$StockAdjustmentImpl) then) =
      __$$StockAdjustmentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      Medicine medicine,
      DateTime date,
      int quantity,
      String type,
      String reason,
      String? notes,
      String? authorizedBy,
      Map<String, dynamic> additionalDetails});

  @override
  $MedicineCopyWith<$Res> get medicine;
}

/// @nodoc
class __$$StockAdjustmentImplCopyWithImpl<$Res>
    extends _$StockAdjustmentCopyWithImpl<$Res, _$StockAdjustmentImpl>
    implements _$$StockAdjustmentImplCopyWith<$Res> {
  __$$StockAdjustmentImplCopyWithImpl(
      _$StockAdjustmentImpl _value, $Res Function(_$StockAdjustmentImpl) _then)
      : super(_value, _then);

  /// Create a copy of StockAdjustment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? medicine = null,
    Object? date = null,
    Object? quantity = null,
    Object? type = null,
    Object? reason = null,
    Object? notes = freezed,
    Object? authorizedBy = freezed,
    Object? additionalDetails = null,
  }) {
    return _then(_$StockAdjustmentImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      medicine: null == medicine
          ? _value.medicine
          : medicine // ignore: cast_nullable_to_non_nullable
              as Medicine,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      reason: null == reason
          ? _value.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      authorizedBy: freezed == authorizedBy
          ? _value.authorizedBy
          : authorizedBy // ignore: cast_nullable_to_non_nullable
              as String?,
      additionalDetails: null == additionalDetails
          ? _value._additionalDetails
          : additionalDetails // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$StockAdjustmentImpl implements _StockAdjustment {
  const _$StockAdjustmentImpl(
      {required this.id,
      required this.medicine,
      required this.date,
      required this.quantity,
      required this.type,
      required this.reason,
      this.notes,
      this.authorizedBy,
      final Map<String, dynamic> additionalDetails = const {}})
      : _additionalDetails = additionalDetails;

  factory _$StockAdjustmentImpl.fromJson(Map<String, dynamic> json) =>
      _$$StockAdjustmentImplFromJson(json);

  @override
  final int id;
  @override
  final Medicine medicine;
  @override
  final DateTime date;
  @override
  final int quantity;
  @override
  final String type;
// 'addition' or 'reduction'
  @override
  final String reason;
  @override
  final String? notes;
  @override
  final String? authorizedBy;
  final Map<String, dynamic> _additionalDetails;
  @override
  @JsonKey()
  Map<String, dynamic> get additionalDetails {
    if (_additionalDetails is EqualUnmodifiableMapView)
      return _additionalDetails;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_additionalDetails);
  }

  @override
  String toString() {
    return 'StockAdjustment(id: $id, medicine: $medicine, date: $date, quantity: $quantity, type: $type, reason: $reason, notes: $notes, authorizedBy: $authorizedBy, additionalDetails: $additionalDetails)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StockAdjustmentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.medicine, medicine) ||
                other.medicine == medicine) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.authorizedBy, authorizedBy) ||
                other.authorizedBy == authorizedBy) &&
            const DeepCollectionEquality()
                .equals(other._additionalDetails, _additionalDetails));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      medicine,
      date,
      quantity,
      type,
      reason,
      notes,
      authorizedBy,
      const DeepCollectionEquality().hash(_additionalDetails));

  /// Create a copy of StockAdjustment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StockAdjustmentImplCopyWith<_$StockAdjustmentImpl> get copyWith =>
      __$$StockAdjustmentImplCopyWithImpl<_$StockAdjustmentImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StockAdjustmentImplToJson(
      this,
    );
  }
}

abstract class _StockAdjustment implements StockAdjustment {
  const factory _StockAdjustment(
      {required final int id,
      required final Medicine medicine,
      required final DateTime date,
      required final int quantity,
      required final String type,
      required final String reason,
      final String? notes,
      final String? authorizedBy,
      final Map<String, dynamic> additionalDetails}) = _$StockAdjustmentImpl;

  factory _StockAdjustment.fromJson(Map<String, dynamic> json) =
      _$StockAdjustmentImpl.fromJson;

  @override
  int get id;
  @override
  Medicine get medicine;
  @override
  DateTime get date;
  @override
  int get quantity;
  @override
  String get type; // 'addition' or 'reduction'
  @override
  String get reason;
  @override
  String? get notes;
  @override
  String? get authorizedBy;
  @override
  Map<String, dynamic> get additionalDetails;

  /// Create a copy of StockAdjustment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StockAdjustmentImplCopyWith<_$StockAdjustmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
