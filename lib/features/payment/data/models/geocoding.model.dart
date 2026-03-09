class GeocodingModel {
  final String? name;
  final String? type;
  final String? slug;
  final String? nameWithType;
  final String? path;
  final String? pathWithType;
  final String? code;
  final String? parentCode;

  GeocodingModel({
    this.name,
    this.type,
    this.slug,
    this.nameWithType,
    this.path,
    this.pathWithType,
    this.code,
    this.parentCode,
  });

  factory GeocodingModel.fromJson(Map<String, dynamic> json) {
    return GeocodingModel(
      name: json['name'] as String?,
      type: json['type'] as String?,
      slug: json['slug'] as String?,
      nameWithType: json['name_with_type'] as String?,
      path: json['path'] as String?,
      pathWithType: json['path_with_type'] as String?,
      code: json['code'] as String?,
      parentCode: json['parent_code'] as String?,
    );
  }
}
