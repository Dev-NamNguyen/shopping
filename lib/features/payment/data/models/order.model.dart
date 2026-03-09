import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';

class OrderModel extends CartModel {
  OrderModel({
    required super.id,
    required super.name,
    required super.imageUrl,
    required super.oldPrice,
    required super.price,
    required super.quantity,
    required super.description,
    required super.shopName,
    required super.variation,
    required super.discount,
    required super.idProduct,
    super.note,
  });
}
