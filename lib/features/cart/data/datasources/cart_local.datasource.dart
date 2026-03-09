import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../payment/data/models/cart.model.dart';

class CartLocalDataSource {
  static const String _cartStorageKey = 'cart_items_new';

  Future<List<CartModel>> getCartItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartString = prefs.getString(_cartStorageKey);

      if (cartString != null && cartString.isNotEmpty) {
        final cartJson = jsonDecode(cartString) as List;
        return cartJson
            .map((item) => CartModel(
                  id: item['id'] ?? '',
                  name: item['name'] ?? '',
                  variation: item['variation'] ?? '',
                  shopName: item['shopName'] ?? 'VNB Mall',
                  description: item['description'] ?? '',
                  oldPrice: (item['oldPrice'] ?? 0.0).toDouble(),
                  price: (item['price'] ?? 0.0).toDouble(),
                  quantity: item['quantity'] ?? 1,
                  imageUrl: item['imageUrl'] ?? '',
                  discount: (item['discount'] ?? 0).toInt(),
                  idProduct: item['idProduct'] ?? '',
                  note: item['note'],
                ))
            .toList();
      }
      return [];
    } catch (e) {
      print('❌ Lỗi khi load cart: $e');
      return [];
    }
  }

  Future<void> saveCartItems(List<CartModel> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = items
          .map((item) => {
                'id': item.id,
                'name': item.name,
                'variation': item.variation,
                'shopName': item.shopName,
                'description': item.description,
                'price': item.price,
                'quantity': item.quantity,
                'imageUrl': item.imageUrl,
                'discount': item.discount,
                'oldPrice': item.oldPrice,
                'idProduct': item.idProduct,
                'note': item.note,
              })
          .toList();
      await prefs.setString(_cartStorageKey, jsonEncode(cartJson));
      print('✅ Đã lưu cart (${items.length} items)');
    } catch (e) {
      print('❌ Lỗi khi save cart: $e');
    }
  }

  Future<void> clearCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cartStorageKey);
      print('✅ Đã xóa cart');
    } catch (e) {
      print('❌ Lỗi khi xóa cart: $e');
    }
  }
}
