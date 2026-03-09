import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';

abstract class SearchRepository {
  Future<ProductEntity> getProducts();
  // Future<SearchEntity> getSearchSuggestions(String query);
  // Future<List<String>> getTrendingKeywords();
  Future<List<String>> getSearchHistory();
  Future<void> addToSearchHistory(String query);
  Future<void> clearSearchHistory();
  Future<void> removeFromSearchHistory(String query);
  // Future<ProductEntity> searchProducts(String query);
}
