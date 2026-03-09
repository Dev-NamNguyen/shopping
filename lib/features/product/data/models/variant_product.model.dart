class VariantProductModel {
  final String id;
  final String colorName;
  final String colorCode;
  final String sku;
  final String name;
  final double price;
  final double oldPrice;
  final bool inStock;
  final String image;
  final String imageAbs;
  final List<String> images;
  bool? isActive;

  VariantProductModel({
    this.name = "",
    this.price = 0.0,
    this.oldPrice = 0.0,
    this.images = const [],
    this.isActive = false,
    this.id = "",
    this.colorName = "",
    this.colorCode = "",
    this.sku = "",
    this.inStock = false,
    this.image = "",
    this.imageAbs = "",
  });

  factory VariantProductModel.fromJson(Map<String, dynamic> json) {
    return VariantProductModel(
      id: json['id'] as String? ?? "",
      name: json['name'] as String? ?? "",
      price: (json['price'] as int? ?? 0).toDouble(),
      oldPrice: (json['oldPrice'] as int? ?? 0).toDouble(),
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isActive: json['isActive'] as bool? ?? false,
      colorName: json['colorName'] as String? ?? "",
      colorCode: json['colorCode'] as String? ?? "",
      sku: json['sku'] as String? ?? "",
      inStock: json['inStock'] as bool? ?? false,
      image: json['image'] as String? ?? "",
      imageAbs: json['imageAbs'] as String? ?? "",
    );
  }

  @override
  String toString() {
    return "VariantProductModel: {"
        "name: $name, "
        "price: $price, "
        "oldPrice: $oldPrice, "
        "images: ${images.join(', ')}"
        "isActive: $isActive, "
        "id: $id, "
        "colorName: $colorName, "
        "colorCode: $colorCode, "
        "sku: $sku, "
        "inStock: $inStock, "
        "image: $image, "
        "imageAbs: $imageAbs"
        "}";
  }
}
