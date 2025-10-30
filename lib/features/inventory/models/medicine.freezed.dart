// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medicine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Medicine _$MedicineFromJson(Map<String, dynamic> json) {
  return _Medicine.fromJson(json);
}

/// @nodoc
mixin _$Medicine {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get manufacturer => throw _privateConstructorUsedError;
  double get mrp => throw _privateConstructorUsedError;
  double get purchasePrice => throw _privateConstructorUsedError;
  double get sellingPrice => throw _privateConstructorUsedError;
  int get currentStock => throw _privateConstructorUsedError;
  int get minStockLevel => throw _privateConstructorUsedError;
  String get batchNumber => throw _privateConstructorUsedError;
  DateTime get expiryDate => throw _privateConstructorUsedError;
  DateTime get manufactureDate => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;
  String? get composition => throw _privateConstructorUsedError;
  String? get hsnCode => throw _privateConstructorUsedError;
  bool get isPrescriptionRequired => throw _privateConstructorUsedError;
  String? get packSize => throw _privateConstructorUsedError;
  String? get unit => throw _privateConstructorUsedError;
  String? get location => throw _privateConstructorUsedError;
  String? get barcode => throw _privateConstructorUsedError;
  DateTime? get lastRestockDate => throw _privateConstructorUsedError;
  DateTime? get lastSaleDate => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  /// Serializes this Medicine to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Medicine
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MedicineCopyWith<Medicine> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MedicineCopyWith<$Res> {
  factory $MedicineCopyWith(Medicine value, $Res Function(Medicine) then) =
      _$MedicineCopyWithImpl<$Res, Medicine>;
  @useResult
  $Res call(
      {int id,
      String name,
      String manufacturer,
      double mrp,
      double purchasePrice,
      double sellingPrice,
      int currentStock,
      int minStockLevel,
      String batchNumber,
      DateTime expiryDate,
      DateTime manufactureDate,
      String? description,
      String? category,
      String? composition,
      String? hsnCode,
      bool isPrescriptionRequired,
      String? packSize,
      String? unit,
      String? location,
      String? barcode,
      DateTime? lastRestockDate,
      DateTime? lastSaleDate,
      bool isActive});
}

/// @nodoc
class _$MedicineCopyWithImpl<$Res, $Val extends Medicine>
    implements $MedicineCopyWith<$Res> {
  _$MedicineCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Medicine
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? manufacturer = null,
    Object? mrp = null,
    Object? purchasePrice = null,
    Object? sellingPrice = null,
    Object? currentStock = null,
    Object? minStockLevel = null,
    Object? batchNumber = null,
    Object? expiryDate = null,
    Object? manufactureDate = null,
    Object? description = freezed,
    Object? category = freezed,
    Object? composition = freezed,
    Object? hsnCode = freezed,
    Object? isPrescriptionRequired = null,
    Object? packSize = freezed,
    Object? unit = freezed,
    Object? location = freezed,
    Object? barcode = freezed,
    Object? lastRestockDate = freezed,
    Object? lastSaleDate = freezed,
    Object? isActive = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      manufacturer: null == manufacturer
          ? _value.manufacturer
          : manufacturer // ignore: cast_nullable_to_non_nullable
              as String,
      mrp: null == mrp
          ? _value.mrp
          : mrp // ignore: cast_nullable_to_non_nullable
              as double,
      purchasePrice: null == purchasePrice
          ? _value.purchasePrice
          : purchasePrice // ignore: cast_nullable_to_non_nullable
              as double,
      sellingPrice: null == sellingPrice
          ? _value.sellingPrice
          : sellingPrice // ignore: cast_nullable_to_non_nullable
              as double,
      currentStock: null == currentStock
          ? _value.currentStock
          : currentStock // ignore: cast_nullable_to_non_nullable
              as int,
      minStockLevel: null == minStockLevel
          ? _value.minStockLevel
          : minStockLevel // ignore: cast_nullable_to_non_nullable
              as int,
      batchNumber: null == batchNumber
          ? _value.batchNumber
          : batchNumber // ignore: cast_nullable_to_non_nullable
              as String,
      expiryDate: null == expiryDate
          ? _value.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      manufactureDate: null == manufactureDate
          ? _value.manufactureDate
          : manufactureDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      composition: freezed == composition
          ? _value.composition
          : composition // ignore: cast_nullable_to_non_nullable
              as String?,
      hsnCode: freezed == hsnCode
          ? _value.hsnCode
          : hsnCode // ignore: cast_nullable_to_non_nullable
              as String?,
      isPrescriptionRequired: null == isPrescriptionRequired
          ? _value.isPrescriptionRequired
          : isPrescriptionRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      packSize: freezed == packSize
          ? _value.packSize
          : packSize // ignore: cast_nullable_to_non_nullable
              as String?,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      location: freezed == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String?,
      barcode: freezed == barcode
          ? _value.barcode
          : barcode // ignore: cast_nullable_to_non_nullable
              as String?,
      lastRestockDate: freezed == lastRestockDate
          ? _value.lastRestockDate
          : lastRestockDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastSaleDate: freezed == lastSaleDate
          ? _value.lastSaleDate
          : lastSaleDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$MedicineImplCopyWith<$Res>
    implements $MedicineCopyWith<$Res> {
  factory _$$MedicineImplCopyWith(
          _$MedicineImpl value, $Res Function(_$MedicineImpl) then) =
      __$$MedicineImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String manufacturer,
      double mrp,
      double purchasePrice,
      double sellingPrice,
      int currentStock,
      int minStockLevel,
      String batchNumber,
      DateTime expiryDate,
      DateTime manufactureDate,
      String? description,
      String? category,
      String? composition,
      String? hsnCode,
      bool isPrescriptionRequired,
      String? packSize,
      String? unit,
      String? location,
      String? barcode,
      DateTime? lastRestockDate,
      DateTime? lastSaleDate,
      bool isActive});
}

/// @nodoc
class __$$MedicineImplCopyWithImpl<$Res>
    extends _$MedicineCopyWithImpl<$Res, _$MedicineImpl>
    implements _$$MedicineImplCopyWith<$Res> {
  __$$MedicineImplCopyWithImpl(
      _$MedicineImpl _value, $Res Function(_$MedicineImpl) _then)
      : super(_value, _then);

  /// Create a copy of Medicine
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? manufacturer = null,
    Object? mrp = null,
    Object? purchasePrice = null,
    Object? sellingPrice = null,
    Object? currentStock = null,
    Object? minStockLevel = null,
    Object? batchNumber = null,
    Object? expiryDate = null,
    Object? manufactureDate = null,
    Object? description = freezed,
    Object? category = freezed,
    Object? composition = freezed,
    Object? hsnCode = freezed,
    Object? isPrescriptionRequired = null,
    Object? packSize = freezed,
    Object? unit = freezed,
    Object? location = freezed,
    Object? barcode = freezed,
    Object? lastRestockDate = freezed,
    Object? lastSaleDate = freezed,
    Object? isActive = null,
  }) {
    return _then(_$MedicineImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      manufacturer: null == manufacturer
          ? _value.manufacturer
          : manufacturer // ignore: cast_nullable_to_non_nullable
              as String,
      mrp: null == mrp
          ? _value.mrp
          : mrp // ignore: cast_nullable_to_non_nullable
              as double,
      purchasePrice: null == purchasePrice
          ? _value.purchasePrice
          : purchasePrice // ignore: cast_nullable_to_non_nullable
              as double,
      sellingPrice: null == sellingPrice
          ? _value.sellingPrice
          : sellingPrice // ignore: cast_nullable_to_non_nullable
              as double,
      currentStock: null == currentStock
          ? _value.currentStock
          : currentStock // ignore: cast_nullable_to_non_nullable
              as int,
      minStockLevel: null == minStockLevel
          ? _value.minStockLevel
          : minStockLevel // ignore: cast_nullable_to_non_nullable
              as int,
      batchNumber: null == batchNumber
          ? _value.batchNumber
          : batchNumber // ignore: cast_nullable_to_non_nullable
              as String,
      expiryDate: null == expiryDate
          ? _value.expiryDate
          : expiryDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      manufactureDate: null == manufactureDate
          ? _value.manufactureDate
          : manufactureDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      category: freezed == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as String?,
      composition: freezed == composition
          ? _value.composition
          : composition // ignore: cast_nullable_to_non_nullable
              as String?,
      hsnCode: freezed == hsnCode
          ? _value.hsnCode
          : hsnCode // ignore: cast_nullable_to_non_nullable
              as String?,
      isPrescriptionRequired: null == isPrescriptionRequired
          ? _value.isPrescriptionRequired
          : isPrescriptionRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      packSize: freezed == packSize
          ? _value.packSize
          : packSize // ignore: cast_nullable_to_non_nullable
              as String?,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      location: freezed == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String?,
      barcode: freezed == barcode
          ? _value.barcode
          : barcode // ignore: cast_nullable_to_non_nullable
              as String?,
      lastRestockDate: freezed == lastRestockDate
          ? _value.lastRestockDate
          : lastRestockDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastSaleDate: freezed == lastSaleDate
          ? _value.lastSaleDate
          : lastSaleDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$MedicineImpl with DiagnosticableTreeMixin implements _Medicine {
  const _$MedicineImpl(
      {required this.id,
      required this.name,
      required this.manufacturer,
      required this.mrp,
      required this.purchasePrice,
      required this.sellingPrice,
      required this.currentStock,
      required this.minStockLevel,
      required this.batchNumber,
      required this.expiryDate,
      required this.manufactureDate,
      this.description,
      this.category,
      this.composition,
      this.hsnCode,
      this.isPrescriptionRequired = false,
      this.packSize,
      this.unit,
      this.location,
      this.barcode,
      this.lastRestockDate,
      this.lastSaleDate,
      this.isActive = true});

  factory _$MedicineImpl.fromJson(Map<String, dynamic> json) =>
      _$$MedicineImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final String manufacturer;
  @override
  final double mrp;
  @override
  final double purchasePrice;
  @override
  final double sellingPrice;
  @override
  final int currentStock;
  @override
  final int minStockLevel;
  @override
  final String batchNumber;
  @override
  final DateTime expiryDate;
  @override
  final DateTime manufactureDate;
  @override
  final String? description;
  @override
  final String? category;
  @override
  final String? composition;
  @override
  final String? hsnCode;
  @override
  @JsonKey()
  final bool isPrescriptionRequired;
  @override
  final String? packSize;
  @override
  final String? unit;
  @override
  final String? location;
  @override
  final String? barcode;
  @override
  final DateTime? lastRestockDate;
  @override
  final DateTime? lastSaleDate;
  @override
  @JsonKey()
  final bool isActive;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'Medicine(id: $id, name: $name, manufacturer: $manufacturer, mrp: $mrp, purchasePrice: $purchasePrice, sellingPrice: $sellingPrice, currentStock: $currentStock, minStockLevel: $minStockLevel, batchNumber: $batchNumber, expiryDate: $expiryDate, manufactureDate: $manufactureDate, description: $description, category: $category, composition: $composition, hsnCode: $hsnCode, isPrescriptionRequired: $isPrescriptionRequired, packSize: $packSize, unit: $unit, location: $location, barcode: $barcode, lastRestockDate: $lastRestockDate, lastSaleDate: $lastSaleDate, isActive: $isActive)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'Medicine'))
      ..add(DiagnosticsProperty('id', id))
      ..add(DiagnosticsProperty('name', name))
      ..add(DiagnosticsProperty('manufacturer', manufacturer))
      ..add(DiagnosticsProperty('mrp', mrp))
      ..add(DiagnosticsProperty('purchasePrice', purchasePrice))
      ..add(DiagnosticsProperty('sellingPrice', sellingPrice))
      ..add(DiagnosticsProperty('currentStock', currentStock))
      ..add(DiagnosticsProperty('minStockLevel', minStockLevel))
      ..add(DiagnosticsProperty('batchNumber', batchNumber))
      ..add(DiagnosticsProperty('expiryDate', expiryDate))
      ..add(DiagnosticsProperty('manufactureDate', manufactureDate))
      ..add(DiagnosticsProperty('description', description))
      ..add(DiagnosticsProperty('category', category))
      ..add(DiagnosticsProperty('composition', composition))
      ..add(DiagnosticsProperty('hsnCode', hsnCode))
      ..add(
          DiagnosticsProperty('isPrescriptionRequired', isPrescriptionRequired))
      ..add(DiagnosticsProperty('packSize', packSize))
      ..add(DiagnosticsProperty('unit', unit))
      ..add(DiagnosticsProperty('location', location))
      ..add(DiagnosticsProperty('barcode', barcode))
      ..add(DiagnosticsProperty('lastRestockDate', lastRestockDate))
      ..add(DiagnosticsProperty('lastSaleDate', lastSaleDate))
      ..add(DiagnosticsProperty('isActive', isActive));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MedicineImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.manufacturer, manufacturer) ||
                other.manufacturer == manufacturer) &&
            (identical(other.mrp, mrp) || other.mrp == mrp) &&
            (identical(other.purchasePrice, purchasePrice) ||
                other.purchasePrice == purchasePrice) &&
            (identical(other.sellingPrice, sellingPrice) ||
                other.sellingPrice == sellingPrice) &&
            (identical(other.currentStock, currentStock) ||
                other.currentStock == currentStock) &&
            (identical(other.minStockLevel, minStockLevel) ||
                other.minStockLevel == minStockLevel) &&
            (identical(other.batchNumber, batchNumber) ||
                other.batchNumber == batchNumber) &&
            (identical(other.expiryDate, expiryDate) ||
                other.expiryDate == expiryDate) &&
            (identical(other.manufactureDate, manufactureDate) ||
                other.manufactureDate == manufactureDate) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.composition, composition) ||
                other.composition == composition) &&
            (identical(other.hsnCode, hsnCode) || other.hsnCode == hsnCode) &&
            (identical(other.isPrescriptionRequired, isPrescriptionRequired) ||
                other.isPrescriptionRequired == isPrescriptionRequired) &&
            (identical(other.packSize, packSize) ||
                other.packSize == packSize) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.barcode, barcode) || other.barcode == barcode) &&
            (identical(other.lastRestockDate, lastRestockDate) ||
                other.lastRestockDate == lastRestockDate) &&
            (identical(other.lastSaleDate, lastSaleDate) ||
                other.lastSaleDate == lastSaleDate) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        name,
        manufacturer,
        mrp,
        purchasePrice,
        sellingPrice,
        currentStock,
        minStockLevel,
        batchNumber,
        expiryDate,
        manufactureDate,
        description,
        category,
        composition,
        hsnCode,
        isPrescriptionRequired,
        packSize,
        unit,
        location,
        barcode,
        lastRestockDate,
        lastSaleDate,
        isActive
      ]);

  /// Create a copy of Medicine
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MedicineImplCopyWith<_$MedicineImpl> get copyWith =>
      __$$MedicineImplCopyWithImpl<_$MedicineImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MedicineImplToJson(
      this,
    );
  }
}

abstract class _Medicine implements Medicine {
  const factory _Medicine(
      {required final int id,
      required final String name,
      required final String manufacturer,
      required final double mrp,
      required final double purchasePrice,
      required final double sellingPrice,
      required final int currentStock,
      required final int minStockLevel,
      required final String batchNumber,
      required final DateTime expiryDate,
      required final DateTime manufactureDate,
      final String? description,
      final String? category,
      final String? composition,
      final String? hsnCode,
      final bool isPrescriptionRequired,
      final String? packSize,
      final String? unit,
      final String? location,
      final String? barcode,
      final DateTime? lastRestockDate,
      final DateTime? lastSaleDate,
      final bool isActive}) = _$MedicineImpl;

  factory _Medicine.fromJson(Map<String, dynamic> json) =
      _$MedicineImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  String get manufacturer;
  @override
  double get mrp;
  @override
  double get purchasePrice;
  @override
  double get sellingPrice;
  @override
  int get currentStock;
  @override
  int get minStockLevel;
  @override
  String get batchNumber;
  @override
  DateTime get expiryDate;
  @override
  DateTime get manufactureDate;
  @override
  String? get description;
  @override
  String? get category;
  @override
  String? get composition;
  @override
  String? get hsnCode;
  @override
  bool get isPrescriptionRequired;
  @override
  String? get packSize;
  @override
  String? get unit;
  @override
  String? get location;
  @override
  String? get barcode;
  @override
  DateTime? get lastRestockDate;
  @override
  DateTime? get lastSaleDate;
  @override
  bool get isActive;

  /// Create a copy of Medicine
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MedicineImplCopyWith<_$MedicineImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
