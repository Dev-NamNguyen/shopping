class CartModel {
  final String id;
  final String name;
  final String variation;
  final String shopName;
  final String description;
  final double oldPrice;
  final double price;
  final String idProduct;
  int quantity;
  bool isSelected = false;
  final String imageUrl;
  final int discount;
  final String? note;
  bool isDeleted = false;

  CartModel({
    required this.id,
    required this.name,
    required this.variation,
    required this.shopName,
    required this.description,
    required this.oldPrice,
    required this.price,
    required this.quantity,
    required this.imageUrl,
    required this.idProduct,
    this.note,
    this.discount = 0,
  });

  double get totalPrice => price * quantity;

  @override
  String toString() {
    return 'CartModel(id: $id, name   : $name, variation: $variation, shopName: $shopName, description: $description, oldPrice: $oldPrice, quantity: $quantity, imageUrl: $imageUrl, idProduct: $idProduct, note: $note, discount: $discount)';
  }
}
