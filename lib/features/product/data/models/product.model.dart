class ProductModel {
  final String? id;
  final String? name;
  final double? price;
  final double? oldPrice;
  final int? discount;
  final String? imageUrl;
  final String? link;
  final List<String>? brands;

  ProductModel({
    this.id,
    this.name,
    this.price,
    this.oldPrice,
    this.discount,
    this.imageUrl,
    this.link,
    this.brands,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      price: json['price'] is double
          ? double.tryParse(json['price'])
          : (json['price'] is int ? (json['price'] as int).toDouble() : null),
      oldPrice: json['old_price'] is double
          ? double.tryParse(json['old_price'])
          : (json['old_price'] is int
              ? (json['old_price'] as int).toDouble()
              : null),
      discount: json['discount'] is int
          ? json['discount'] as int
          : (json['discount'] is String
              ? int.tryParse(json['discount'])
              : null),
      imageUrl: json['image'] as String?,
      link: json['link'] as String?,
      brands:
          (json['brands'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );
  }

  static List<ProductModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => ProductModel.fromJson(json)).toList();
  }
}
