import '../entities/cart_item.entity.dart';

abstract class CartRepository {
  Future<List<CartItemEntity>> getCartItems();
  Future<void> saveCartItems(List<CartItemEntity> items);
  Future<void> addItem(CartItemEntity item);
  Future<void> updateItem(CartItemEntity item);
  Future<void> removeItem(String itemId);
  Future<void> clearCart();
  Future<int> getTotalQuantity();
  Future<double> getTotalAmount();
}
