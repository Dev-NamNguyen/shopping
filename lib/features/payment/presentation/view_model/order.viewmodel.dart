import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';

class OrderViewModel with ChangeNotifier {
  TotalCart _totalCart = TotalCart(
    totalOriginalPrice: 0,
    totalPrice: 0,
    shippingFee: 0,
    totalDiscountValue: 0,
    quantity: 0,
  );

  TotalCart get totalCart => _totalCart;

  void updateTotalCart(TotalCart newTotalCart) {
    _totalCart = newTotalCart;
    notifyListeners();
  }
}
