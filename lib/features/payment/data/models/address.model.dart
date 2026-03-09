class AddressModel {
  final String? id;
  final String? name;
  final String? phone;
  final String? location;
  final String? addressDetail;
  final bool? isDefault;
  final String? addressType;

  AddressModel({
    this.id,
    this.name,
    this.phone,
    this.location,
    this.addressDetail,
    this.isDefault,
    this.addressType,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      location: json['location'] ?? '',
      addressDetail: json['addressDetail'] ?? '',
      isDefault: json['isDefault'] ?? false,
      addressType: json['addressType'] ?? 'Nhà Riêng',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'location': location,
      'addressDetail': addressDetail,
      'isDefault': isDefault,
      'addressType': addressType,
    };
  }

  AddressModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? location,
    String? addressDetail,
    bool? isDefault,
    String? addressType,
  }) {
    return AddressModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      addressDetail: addressDetail ?? this.addressDetail,
      isDefault: isDefault ?? this.isDefault,
      addressType: addressType ?? this.addressType,
    );
  }

  String get fullAddress {
    return '$addressDetail, $location';
  }

  String get displayName {
    return '$name (+84) ${phone?.replaceAll(RegExp(r'^0'), '')}';
  }

  bool get isValid {
    return name?.isNotEmpty == true &&
        phone?.isNotEmpty == true &&
        location?.isNotEmpty == true &&
        addressDetail?.isNotEmpty == true;
  }
}
