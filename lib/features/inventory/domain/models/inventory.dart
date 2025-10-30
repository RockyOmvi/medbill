class Inventory {
  final int? id;
  final int storeId;
  final String medicineName;
  final String manufacturer;
  final String? batchNumber;
  final DateTime expiryDate;
  final int quantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? location;
  final bool requiresPrescription;
  final DateTime lastUpdated;

  Inventory({
    this.id,
    required this.storeId,
    required this.medicineName,
    required this.manufacturer,
    this.batchNumber,
    required this.expiryDate,
    required this.quantity,
    required this.purchasePrice,
    required this.sellingPrice,
    this.location,
    required this.requiresPrescription,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'store_id': storeId,
      'medicine_name': medicineName,
      'manufacturer': manufacturer,
      'batch_number': batchNumber,
      'expiry_date': expiryDate.toIso8601String(),
      'quantity': quantity,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'location': location,
      'requires_prescription': requiresPrescription ? 1 : 0,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  factory Inventory.fromMap(Map<String, dynamic> map) {
    return Inventory(
      id: map['id'] as int?,
      storeId: map['store_id'] as int,
      medicineName: map['medicine_name'] as String,
      manufacturer: map['manufacturer'] as String,
      batchNumber: map['batch_number'] as String?,
      expiryDate: DateTime.parse(map['expiry_date'] as String),
      quantity: map['quantity'] as int,
      purchasePrice: map['purchase_price'] as double,
      sellingPrice: map['selling_price'] as double,
      location: map['location'] as String?,
      requiresPrescription: map['requires_prescription'] == 1,
      lastUpdated: DateTime.parse(map['last_updated'] as String),
    );
  }

  Inventory copyWith({
    int? id,
    int? storeId,
    String? medicineName,
    String? manufacturer,
    String? batchNumber,
    DateTime? expiryDate,
    int? quantity,
    double? purchasePrice,
    double? sellingPrice,
    String? location,
    bool? requiresPrescription,
    DateTime? lastUpdated,
  }) {
    return Inventory(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      medicineName: medicineName ?? this.medicineName,
      manufacturer: manufacturer ?? this.manufacturer,
      batchNumber: batchNumber ?? this.batchNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      quantity: quantity ?? this.quantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      location: location ?? this.location,
      requiresPrescription: requiresPrescription ?? this.requiresPrescription,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
