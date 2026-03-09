class ProductEntity {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String imageUrl;

  ProductEntity({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.imageUrl,
  });

  @override
  String toString() {
    return 'ProductEntity(id: $id, name: $name, description: $description, price: $price, imageUrl: $imageUrl)';
  }
}
