import 'package:freezed_annotation/freezed_annotation.dart';

part 'supplier.freezed.dart';
part 'supplier.g.dart';

@freezed
class Supplier with _$Supplier {
  const factory Supplier({
    required int id,
    required String name,
    String? contactPerson,
    required String phone,
    String? email,
    required String address,
    String? gstNumber,
    String? dlNumber,
    String? bankName,
    String? accountNumber,
    String? ifscCode,
    String? panNumber,
    String? notes,
    @Default(true) bool isActive,
    DateTime? lastOrderDate,
    @Default({}) Map<String, dynamic> additionalDetails,
  }) = _Supplier;

  factory Supplier.fromJson(Map<String, dynamic> json) => _$SupplierFromJson(json);
}