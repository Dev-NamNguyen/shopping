import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';
import 'package:vnb_ban_hang/features/search/data/services/search.service.dart';
import 'package:vnb_ban_hang/features/search/domain/repositories/search.repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchService searchService;

  SearchRepositoryImpl({required this.searchService});

  @override
  Future<ProductEntity> getProducts() async {
    final products = await searchService.fetchProducts();
    return ProductEntity(products: products);
  }

  // @override
  // Future<SearchEntity> getSearchSuggestions(String query) async {
  //   final suggestions = await searchService.getSearchSuggestions(query);
  //   final history = await searchService.getSearchHistory();
  //   final trending = await searchService.getTrendingKeywords();

  //   return SearchEntity(
  //     suggestions: suggestions
  //         .map((s) => SearchSuggestion(title: s, category: ''))
  //         .toList(),
  //     searchHistory: history,
  //     trendingKeywords: trending,
  //   );
  // }

  // @override
  // Future<List<String>> getTrendingKeywords() async {
  //   return await searchService.getTrendingKeywords();
  // }

  @override
  Future<List<String>> getSearchHistory() async {
    return await searchService.getSearchHistory();
  }

  @override
  Future<void> addToSearchHistory(String query) async {
    await searchService.addToSearchHistory(query);
  }

  @override
  Future<void> clearSearchHistory() async {
    await searchService.clearSearchHistory();
  }

  @override
  Future<void> removeFromSearchHistory(String query) async {
    await searchService.removeFromSearchHistory(query);
  }

  // @override
  // Future<ProductEntity> searchProducts(String query) async {
  //   final products = await searchService.searchProducts(query);
  //   return ProductEntity(products: products);
  // }
}
