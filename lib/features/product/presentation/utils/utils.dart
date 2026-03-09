String generateApiPoint({String? type, String? brand}) {
  if (brand != null && type != null && type.isNotEmpty && brand.isNotEmpty) {
    return "/${brand}_$type.json";
  }

  // This method can be used to fetch products by type or brand
  if (brand != null && brand.isNotEmpty) {
    return "/$brand.json";
  }

  if (type != null && type.isNotEmpty) {
    return "/$type.json";
  }

  return "";
}
