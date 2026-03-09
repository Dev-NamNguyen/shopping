class NotificationModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String subCategory;
  final Product? product;
  final DateTime time;
  final bool read;

  NotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.subCategory,
    this.product,
    required this.time,
    this.read = false,
  });
}

class Product {
  final String id;
  final String name;
  final String productType;
  final List<Product> products;

  Product({
    this.id = '',
    this.name = '',
    this.productType = '',
    this.products = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      productType: json['productType'] as String,
      products: (json['products'] as List<dynamic>?)
              ?.map((e) => Product.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  String toString() {
    return 'Product{id: $id, name: $name, productType: $productType, products: $products}';
  }
}
