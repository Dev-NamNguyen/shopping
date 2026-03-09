import '../../domain/entities/cart_item.entity.dart';
import '../../domain/repositories/cart.repository.dart';
import '../datasources/cart_local.datasource.dart';
import '../../../payment/data/models/cart.model.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource _localDataSource;

  CartRepositoryImpl(this._localDataSource);

  @override
  Future<List<CartItemEntity>> getCartItems() async {
    final cartModels = await _localDataSource.getCartItems();
    return cartModels
        .map((model) => CartItemEntity(
              id: model.id,
              name: model.name,
              variation: model.variation,
              shopName: model.shopName,
              description: model.description,
              price: model.price,
              quantity: model.quantity,
              imageUrl: model.imageUrl,
              discount: model.discount,
              idProduct: model.idProduct,
              oldPrice: model.oldPrice,
              note: model.note,
            ))
        .toList();
  }

  @override
  Future<void> saveCartItems(List<CartItemEntity> items) async {
    final cartModels = items
        .map((entity) => CartModel(
              id: entity.id,
              name: entity.name,
              variation: entity.variation,
              shopName: entity.shopName,
              description: entity.description,
              oldPrice: entity.oldPrice,
              price: entity.price,
              quantity: entity.quantity,
              imageUrl: entity.imageUrl,
              discount: entity.discount,
              idProduct: entity.idProduct,
              note: entity.note,
            ))
        .toList();

    await _localDataSource.saveCartItems(cartModels);
  }

  @override
  Future<void> addItem(CartItemEntity item) async {
    final currentItems = await getCartItems();
    currentItems.add(item);
    await saveCartItems(currentItems);
  }

  @override
  Future<void> updateItem(CartItemEntity item) async {
    final currentItems = await getCartItems();
    final index = currentItems.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      currentItems[index] = item;
      await saveCartItems(currentItems);
    }
  }

  @override
  Future<void> removeItem(String itemId) async {
    final currentItems = await getCartItems();
    currentItems.removeWhere((item) => item.id == itemId);
    await saveCartItems(currentItems);
  }

  @override
  Future<void> clearCart() async {
    await _localDataSource.clearCart();
  }

  @override
  Future<int> getTotalQuantity() async {
    final items = await getCartItems();
    return items.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  @override
  Future<double> getTotalAmount() async {
    final items = await getCartItems();
    return items.fold<double>(0.0, (sum, item) => sum + item.totalAmount);
  }
}
