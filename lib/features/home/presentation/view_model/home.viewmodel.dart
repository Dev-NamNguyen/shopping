import 'package:flutter/material.dart';

class HomeViewModel with ChangeNotifier {
  final PageController pageController = PageController();
  int _currentTab = 0;
  int get currentTab => _currentTab;

  void setCurrentTab(int index) {
    print("Current tab changed to: $index");
    _currentTab = index;
    //pageController.animateToPage(
    //  index,
    //  duration: const Duration(milliseconds: 300),
    //  curve: Curves.easeInOut,
    //);
    notifyListeners();
  }

  @override
  dispose() {
    pageController.dispose();
    super.dispose();
  }
}
