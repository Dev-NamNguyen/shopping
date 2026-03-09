import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';

TotalCart totalFinalPayment(List<CartModel> carts) {
  double totalPrice = 0.0;
  double totalOriginalPrice = 0.0;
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
    totalPrice: totalPrice,
    totalOriginalPrice: totalOriginalPrice,
    shippingFee: shippingFee,
    totalDiscountValue: discount,
    quantity: quantity,
  );
}
