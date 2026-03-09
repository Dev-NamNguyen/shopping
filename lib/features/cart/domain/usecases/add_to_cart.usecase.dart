import 'package:vnb_ban_hang/features/cart/domain/entities/cart_item.entity.dart';
import 'package:vnb_ban_hang/features/cart/domain/repositories/cart.repository.dart';

class AddToCartUseCase {
  final CartRepository _repository;

  AddToCartUseCase(this._repository);

  Future<void> call({
    required String productName,
    required String brand,
    required double price,
    required String imageUrl,
    required String selectedColor,
    String? selectedSize,
    required int quantity,
    required String idProduct,
    required double oldPrice,
    int discount = 0,
  }) async {
    print(
      'Usecase Adding to cart: $productName, Color: $selectedColor, Size: $selectedSize, Quantity: $quantity , ID: $idProduct , Old Price: $oldPrice, Discount: $discount Price: $price',
    );

    final variation = selectedSize != null
        ? '$selectedColor - Size $selectedSize'
        : selectedColor;

    final productId =
        '${productName}_${selectedColor}_${selectedSize ?? 'nosize'}'
            .hashCode
            .toString();

    final existingItems = await _repository.getCartItems();
    final existingIndex = existingItems.indexWhere(
      (item) => item.id == productId,
    );

    if (existingIndex != -1) {
      // Update existing item quantity
      final existingItem = existingItems[existingIndex];
      final updatedItem = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );
      await _repository.updateItem(updatedItem);
    } else {
      // Add new item
      final newItem = CartItemEntity(
        id: productId,
        name: productName,
        variation: variation,
        shopName: 'VNB Mall',
        description: '',
        price: price,
        oldPrice: oldPrice,
        quantity: quantity,
        imageUrl: imageUrl,
        idProduct: idProduct,
        discount: discount,
      );

      await _repository.addItem(newItem);
    }
  }
}
