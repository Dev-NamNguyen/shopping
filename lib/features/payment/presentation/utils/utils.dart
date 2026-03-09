import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/payment/domain/entities/summary_order.model.dart';

TotalCart totalOrderPayment(List<OrderModel> carts) {
  double totalOriginalPrice = 0.0;
  double totalPrice = 0.0;
  double shippingFee = 27000;
  double discount = 0.0;
  int quantity = 0;
  for (final element in carts) {
    totalOriginalPrice += element.oldPrice * element.quantity;
    totalPrice += element.price * element.quantity; // Example shipping fee
    discount += (element.price * element.discount / 100) * element.quantity;
    quantity += element.quantity;
  }

  return TotalCart(
    totalOriginalPrice: totalOriginalPrice,
    totalPrice: totalPrice,
    shippingFee: shippingFee,
    totalDiscountValue: discount,
    quantity: quantity,
  );
}

OrderModel convertCartToOrder(CartModel cart) {
  return OrderModel(
    id: cart.id,
    name: cart.name,
    imageUrl: cart.imageUrl,
    oldPrice: cart.oldPrice,
    price: cart.price,
    quantity: cart.quantity,
    description: cart.description,
    shopName: cart.shopName,
    variation: cart.variation,
    discount: cart.discount,
    idProduct: cart.idProduct,
  );
}

SummaryOrderEntity convertSummaryOrderToEntity(
  List<CartModel> carts,
  TotalCart totalCart,
) {
  final orders = carts.map(convertCartToOrder).toList();
  return SummaryOrderEntity(
    totalCart: totalCart,
    orders: orders,
    note: null, // Assuming note is not provided in this context
  );
}
