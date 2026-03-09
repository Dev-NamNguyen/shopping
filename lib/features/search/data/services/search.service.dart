import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/data/network/network_api_services.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import 'package:vnb_ban_hang/features/product/data/services/product.service.dart';

class SearchService {
  final BaseApiServices apiServices = NetworkApiServices();
  final ProductService productService;

  SearchService(this.productService);

  Future<List<ProductModel>> fetchProducts() {
    return productService.fetchProducts();
  }

  Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(ConstantsApp.searchHistoryKey) ?? [];
  }

  Future<void> addToSearchHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history =
        prefs.getStringList(ConstantsApp.searchHistoryKey) ?? [];

    // Nếu query đã tồn tại, xóa nó khỏi vị trí cũ
    if (history.contains(query)) {
      history.remove(query);
    }

    // Thêm query vào đầu danh sách
    history.insert(0, query);

    // Giới hạn số lượng history (ví dụ: tối đa 20 items)
    if (history.length > 20) {
      history = history.take(20).toList();
    }

    await prefs.setStringList(ConstantsApp.searchHistoryKey, history);
    print(
      'Added "$query" to top of search history. Total items: ${history.length}',
    );
  }

  Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ConstantsApp.searchHistoryKey);
  }

  Future<void> removeFromSearchHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history =
        prefs.getStringList(ConstantsApp.searchHistoryKey) ?? [];

    print('List of search history before removal: $history');

    if (history.contains(query)) {
      print('Removing query: $query from search history');
      history.remove(query);
      await prefs.setStringList(ConstantsApp.searchHistoryKey, history);
    }
  }
}
