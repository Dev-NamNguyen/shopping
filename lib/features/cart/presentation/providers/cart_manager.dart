import 'package:flutter/foundation.dart';
import '../../../payment/data/models/cart.model.dart';
import '../../domain/usecases/add_to_cart.usecase.dart';
import '../../domain/usecases/get_cart_items.usecase.dart';
import '../../domain/usecases/clear_cart.usecase.dart';
import '../../domain/usecases/remove_from_cart.usecase.dart';
import '../../data/repositories/cart.repository.impl.dart';
import '../../data/datasources/cart_local.datasource.dart';

class CartManager extends ChangeNotifier {
  static final CartManager _instance = CartManager._internal();
  factory CartManager() => _instance;
  CartManager._internal() {
    _initializeUseCases();
    _loadCartItems();
  }

  late final AddToCartUseCase _addToCartUseCase;
  late final GetCartItemsUseCase _getCartItemsUseCase;
  late final ClearCartUseCase _clearCartUseCase;
  late final RemoveFromCartUseCase _removeFromCartUseCase;

  final ValueNotifier<List<CartModel>> cartItems =
      ValueNotifier<List<CartModel>>([]);

  void _initializeUseCases() {
    final localDataSource = CartLocalDataSource();
    final repository = CartRepositoryImpl(localDataSource);

    _addToCartUseCase = AddToCartUseCase(repository);
    _getCartItemsUseCase = GetCartItemsUseCase(repository);
    _clearCartUseCase = ClearCartUseCase(repository);
    _removeFromCartUseCase = RemoveFromCartUseCase(repository);
  }

  Future<void> _loadCartItems() async {
    try {
      final items = await _getCartItemsUseCase.call();
      cartItems.value = items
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
      notifyListeners();
    } catch (e) {
      // Handle cart loading error
    }
  }

  Future<void> addToCart({
    required String productName,
    required String brand,
    required double price,
    required double oldPrice,
    required String imageUrl,
    required String selectedColor,
    String? selectedSize,
    required int quantity,
    required String idProduct,
    int discount = 0,
  }) async {
    print(
        'Adding to cart: $productName, Color: $selectedColor, Size: $selectedSize, Quantity: $quantity , ID: $idProduct , Old Price: $oldPrice, Discount: $discount');

    try {
      await _addToCartUseCase.call(
        productName: productName,
        brand: brand,
        price: price,
        imageUrl: imageUrl,
        selectedColor: selectedColor,
        selectedSize: selectedSize,
        quantity: quantity,
        idProduct: idProduct,
        oldPrice: oldPrice, // Assuming price is the old price for simplicity
        discount: discount,
      );

      // Reload cart items để update UI
      await _loadCartItems();


      print('Size: ${selectedSize ?? "N/A"}');
      print('Số lượng: $quantity');
      print('Tổng items: ${cartItems.value.length}');

      print('=========================');
    } catch (e) {
      print('❌ Lỗi khi thêm vào cart: $e');
    }
  }

  Future<void> clearCart() async {
    try {
      await _clearCartUseCase.call();
      cartItems.value = [];
      notifyListeners();
      print('✅ Đã xóa toàn bộ giỏ hàng');
    } catch (e) {
      print('❌ Lỗi khi xóa cart: $e');
    }
  }

  Future<void> removeFromCart(String itemId) async {
    try {
      await _removeFromCartUseCase.call(itemId);

      // Reload cart items để update UI
      await _loadCartItems();

      print('✅ Đã xóa sản phẩm khỏi giỏ hàng: $itemId');
    } catch (e) {
      print('❌ Lỗi khi xóa sản phẩm khỏi cart: $e');
    }
  }

  int getTotalQuantity() {
    return cartItems.value.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  double getTotalAmount() {
    return cartItems.value
        .fold<double>(0.0, (sum, item) => sum + item.totalPrice);
  }

  Future<void> initialize() async {
    await _loadCartItems();
  }
}
