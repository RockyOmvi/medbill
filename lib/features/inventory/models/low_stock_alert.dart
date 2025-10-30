class LowStockAlert {
  final int itemId;
  final String medicineName;
  final int currentQuantity;
  final int minQuantity;
  final DateTime expiryDate;
  final DateTime timestamp;

  LowStockAlert({
    required this.itemId,
    required this.medicineName,
    required this.currentQuantity,
    required this.minQuantity,
    required this.expiryDate,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'item_id': itemId,
      'medicine_name': medicineName,
      'current_quantity': currentQuantity,
      'min_quantity': minQuantity,
      'expiry_date': expiryDate.toIso8601String(),
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory LowStockAlert.fromJson(Map<String, dynamic> json) {
    return LowStockAlert(
      itemId: json['item_id'] as int,
      medicineName: json['medicine_name'] as String,
      currentQuantity: json['current_quantity'] as int,
      minQuantity: json['min_quantity'] as int,
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  int get quantityNeeded => minQuantity - currentQuantity;
  bool get isExpiringSoon => expiryDate.difference(DateTime.now()).inDays <= 90;
  String get status {
    if (currentQuantity == 0) return 'Out of Stock';
    if (isExpiringSoon) return 'Expiring Soon';
    return 'Low Stock';
  }
}