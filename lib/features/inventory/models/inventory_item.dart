class InventoryItem {
  final int? id;
  final String medicineName;
  final String? genericName;
  final String? manufacturer;
  final String batchNumber;
  final DateTime expiryDate;
  final int quantity;
  final int minQuantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? location;
  final String? category;
  final bool requiresPrescription;
  final String? notes;
  final Map<String, dynamic>? medicineDetails;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int storeId;

  InventoryItem({
    this.id,
    required this.medicineName,
    this.genericName,
    this.manufacturer,
    required this.batchNumber,
    required this.expiryDate,
    required this.quantity,
    this.minQuantity = 10,
    required this.purchasePrice,
    required this.sellingPrice,
    this.location,
    this.category,
    this.requiresPrescription = false,
    this.notes,
    this.medicineDetails,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.storeId,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  InventoryItem copyWith({
    int? id,
    String? medicineName,
    String? genericName,
    String? manufacturer,
    String? batchNumber,
    DateTime? expiryDate,
    int? quantity,
    int? minQuantity,
    double? purchasePrice,
    double? sellingPrice,
    String? location,
    String? category,
    bool? requiresPrescription,
    String? notes,
    Map<String, dynamic>? medicineDetails,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? storeId,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      medicineName: medicineName ?? this.medicineName,
      genericName: genericName ?? this.genericName,
      manufacturer: manufacturer ?? this.manufacturer,
      batchNumber: batchNumber ?? this.batchNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      quantity: quantity ?? this.quantity,
      minQuantity: minQuantity ?? this.minQuantity,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      location: location ?? this.location,
      category: category ?? this.category,
      requiresPrescription: requiresPrescription ?? this.requiresPrescription,
      notes: notes ?? this.notes,
      medicineDetails: medicineDetails ?? this.medicineDetails,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      storeId: storeId ?? this.storeId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicine_name': medicineName,
      'generic_name': genericName,
      'manufacturer': manufacturer,
      'batch_number': batchNumber,
      'expiry_date': expiryDate.toIso8601String(),
      'quantity': quantity,
      'min_quantity': minQuantity,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'location': location,
      'category': category,
      'requires_prescription': requiresPrescription ? 1 : 0,
      'notes': notes,
      'medicine_details': medicineDetails,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'store_id': storeId,
    };
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as int?,
      medicineName: json['medicine_name'] as String,
      genericName: json['generic_name'] as String?,
      manufacturer: json['manufacturer'] as String?,
      batchNumber: json['batch_number'] as String,
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      quantity: json['quantity'] as int,
      minQuantity: json['min_quantity'] as int? ?? 10,
      purchasePrice: json['purchase_price'] as double,
      sellingPrice: json['selling_price'] as double,
      location: json['location'] as String?,
      category: json['category'] as String?,
      requiresPrescription: (json['requires_prescription'] as int?) == 1,
      notes: json['notes'] as String?,
      medicineDetails: json['medicine_details'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      storeId: json['store_id'] as int,
    );
  }

  bool get isLowStock => quantity <= minQuantity;
  bool get isExpiringSoon => expiryDate.difference(DateTime.now()).inDays <= 90;
  double get profit => sellingPrice - purchasePrice;
  double get profitMargin => (profit / purchasePrice) * 100;
  double get unitPrice => sellingPrice; // Alias for compatibility

  // Database methods
  Map<String, dynamic> toMap() => toJson();
  factory InventoryItem.fromMap(Map<String, dynamic> map) => InventoryItem.fromJson(map);
}