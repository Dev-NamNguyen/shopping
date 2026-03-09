class CartItemEntity {
  final String id;
  final String name;
  final String variation;
  final String shopName;
  final String description;
  final double price;
  final int quantity;
  final String imageUrl;
  final double oldPrice;
  final int discount;
  final String idProduct;
  final String? note;

  CartItemEntity({
    required this.id,
    required this.name,
    required this.variation,
    required this.shopName,
    required this.description,
    required this.price,
    required this.quantity,
    required this.imageUrl,
    required this.idProduct,
    required this.oldPrice,
    this.discount = 0,
    this.note,
  });

  double get totalPrice => (price - (price * (discount / 100)));
  double get totalAmount => totalPrice * quantity;

  CartItemEntity copyWith({
    String? id,
    String? name,
    String? variation,
    String? shopName,
    String? description,
    double? price,
    int? quantity,
    double? oldPrice,
    String? imageUrl,
    int? discount,
    String? idProduct,
    String? note,
  }) {
    return CartItemEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      variation: variation ?? this.variation,
      shopName: shopName ?? this.shopName,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      discount: discount ?? this.discount,
      idProduct: idProduct ?? this.idProduct,
      oldPrice: oldPrice ?? this.oldPrice,
      note: note ?? this.note,
    );
  }

  @override
  String toString() {
    return 'CartItemEntity(id: $id, name: $name, variation: $variation, shopName: $shopName, description: $description, price: $price, quantity: $quantity, imageUrl: $imageUrl, oldPrice: $oldPrice, discount: $discount, idProduct: $idProduct, note: $note)';
  }
}
