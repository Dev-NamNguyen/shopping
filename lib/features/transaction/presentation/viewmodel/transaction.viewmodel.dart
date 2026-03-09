import 'package:flutter/material.dart';

class TransactionViewModel with ChangeNotifier {
  String currentTab = OrderStatus.baokim.value; // Default tab is 'other'

  void setCurrentTab(String tab) {
    if (currentTab != tab) {
      currentTab = tab;
      notifyListeners();
    }
  }
}

enum OrderStatus {
  pending("Chờ xác nhận"),
  processing("Chờ lấy hàng"),
  shipping("Chờ giao hàng"),
  delivered("Đã giao"),
  cancelled("Đã hủy"),
  baokim("Đơn Bảo kim");

  final String value;

  const OrderStatus(this.value);
}
