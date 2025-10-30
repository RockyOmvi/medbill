class Store {
  final int? id;
  final String name;
  final String? dlNumber;
  final String? gstNumber;
  final String? address;
  final String? phone;
  final String? email;

  Store({
    this.id,
    required this.name,
    this.dlNumber,
    this.gstNumber,
    this.address,
    this.phone,
    this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dl_number': dlNumber,
      'gst_number': gstNumber,
      'address': address,
      'phone': phone,
      'email': email,
    };
  }

  factory Store.fromMap(Map<String, dynamic> map) {
    return Store(
      id: map['id'] as int?,
      name: map['name'] as String,
      dlNumber: map['dl_number'] as String?,
      gstNumber: map['gst_number'] as String?,
      address: map['address'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
    );
  }

  Store copyWith({
    int? id,
    String? name,
    String? dlNumber,
    String? gstNumber,
    String? address,
    String? phone,
    String? email,
  }) {
    return Store(
      id: id ?? this.id,
      name: name ?? this.name,
      dlNumber: dlNumber ?? this.dlNumber,
      gstNumber: gstNumber ?? this.gstNumber,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
    );
  }
}