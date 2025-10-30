class Store {
  final int? id;
  final String name;
  final String? dlNumber;
  final String? gstNumber;
  final String address;
  final String phone;
  final String? email;
  final String? logoPath;
  final String themeColor;
  final String currencySymbol;
  final DateTime createdAt;
  final DateTime updatedAt;

  Store({
    this.id,
    required this.name,
    this.dlNumber,
    this.gstNumber,
    required this.address,
    required this.phone,
    this.email,
    this.logoPath,
    required this.themeColor,
    required this.currencySymbol,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Store copyWith({
    int? id,
    String? name,
    String? dlNumber,
    String? gstNumber,
    String? address,
    String? phone,
    String? email,
    String? logoPath,
    String? themeColor,
    String? currencySymbol,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Store(
      id: id ?? this.id,
      name: name ?? this.name,
      dlNumber: dlNumber ?? this.dlNumber,
      gstNumber: gstNumber ?? this.gstNumber,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      logoPath: logoPath ?? this.logoPath,
      themeColor: themeColor ?? this.themeColor,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dl_number': dlNumber,
      'gst_number': gstNumber,
      'address': address,
      'phone': phone,
      'email': email,
      'logo_path': logoPath,
      'theme_color': themeColor,
      'currency_symbol': currencySymbol,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] as int?,
      name: json['name'] as String,
      dlNumber: json['dl_number'] as String?,
      gstNumber: json['gst_number'] as String?,
      address: json['address'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      logoPath: json['logo_path'] as String?,
      themeColor: json['theme_color'] as String,
      currencySymbol: json['currency_symbol'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  // Database methods
  Map<String, dynamic> toMap() => toJson();
  factory Store.fromMap(Map<String, dynamic> map) => Store.fromJson(map);
}