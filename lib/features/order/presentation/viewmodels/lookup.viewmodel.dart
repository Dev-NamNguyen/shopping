import 'package:flutter/material.dart';

enum LookupState {
  order('Đơn hàng'),
  guarantee('Bảo hành');

  final String value;

  const LookupState(this.value);
}

class LookupViewModel with ChangeNotifier {
  LookupState currentTab = LookupState.order; // Default tab is 'order'

  void setCurrentTab(LookupState tab) {
    if (currentTab != tab) {
      currentTab = tab;
      notifyListeners();
    }
  }
}
