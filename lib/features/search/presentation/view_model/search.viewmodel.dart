import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/search/domain/usecases/search.usecase.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';

class SearchViewModel with ChangeNotifier {
  final SearchUseCase searchUseCase;

  // State
  List<ProductModel> _searchSuggestions = [];
  List<String> _searchHistory = [];
  List<String> _trendingKeywords = [];
  List<ProductModel> _suggestedProducts = []; // Thêm suggested products
  ProductEntity _searchResults = ProductEntity(products: []);
  bool _isLoading = false;
  String _currentQuery = '';

  // Getters
  List<ProductModel> get searchSuggestions => _searchSuggestions;
  List<String> get searchHistory => _searchHistory;
  List<String> get trendingKeywords => _trendingKeywords;
  List<ProductModel> get suggestedProducts => _suggestedProducts; // Thêm getter
  ProductEntity get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String get currentQuery => _currentQuery;

  SearchViewModel({required this.searchUseCase}) {
    testConnection(); // Test connection on initialization
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Load initial data
  Future<void> initialize() async {
    print('SearchViewModel initializing...');
    setLoading(true);
    try {
      await Future.wait(
        [
          await searchUseCase.getProducts(),
          loadSearchHistory(), // Load search history
          loadSuggestedProducts(), // Load suggested products
          // loadTrendingKeywords(), // Will implement later
          _loadDefaultTrendingKeywords(),
        ] as Iterable<Future>,
      );

      // Load trending keywords manually with default data
      // _loadDefaultTrendingKeywords();

      print('SearchViewModel initialized successfully');
    } catch (e) {
      print('Error initializing search: $e');
    } finally {
      setLoading(false);
    }
  }

  // Load default trending keywords
  void _loadDefaultTrendingKeywords() {
    _trendingKeywords = [
      'vợt cầu lông',
      'giày thể thao',
      'áo cầu lông',
      'yonex',
      'victor',
      'lining',
      'phụ kiện',
      'bóng cầu lông',
    ];
    notifyListeners();
  }

  // Load suggested products (10 random products from total list)
  Future<void> loadSuggestedProducts() async {
    try {
      // Get all products using search suggestions (empty query to get all)
      final List<ProductModel> allProducts =
          await searchUseCase.getSearchSuggestions();

      if (allProducts.isNotEmpty) {
        // Shuffle the list and take first 10 items
        List<ProductModel> shuffledProducts = List.from(allProducts);
        shuffledProducts.shuffle();

        // Take maximum 10 products
        _suggestedProducts = shuffledProducts.toList();
        print('Loaded ${_suggestedProducts.length} suggested products');
      } else {
        _suggestedProducts = [];
        print('No products available for suggestions');
      }

      notifyListeners();
    } catch (e) {
      print('Error loading suggested products: $e');
      _suggestedProducts = [];
      notifyListeners();
    }
  }

  // Get search suggestions
  Future<void> getSearchSuggestions({String? query}) async {
    try {
      final searchEntity = await searchUseCase.getSearchSuggestions(
        query: query,
      );
      _searchSuggestions = searchEntity.toList();
      notifyListeners();
    } catch (e) {
      print('Error getting search suggestions: $e');
      _searchSuggestions = [];
      notifyListeners();
    }
  }

  // Load search history
  Future<void> loadSearchHistory() async {
    try {
      _searchHistory = await searchUseCase.getSearchHistory();
      _searchHistory = _searchHistory.take(7).toList(); // Limit to 10 items
      notifyListeners();
    } catch (e) {
      print('Error loading search history: $e');
    }
  }

  // // Load trending keywords
  // Future<void> loadTrendingKeywords() async {
  //   try {
  //     _trendingKeywords = await searchUseCase.getTrendingKeywords();
  //     notifyListeners();
  //   } catch (e) {
  //     print('Error loading trending keywords: $e');
  //   }
  // }

  // Add to search history
  Future<void> addToSearchHistory(String query) async {
    try {
      await searchUseCase.addToSearchHistory(query);
      await loadSearchHistory(); // Refresh history
    } catch (e) {
      print('Error adding to search history: $e');
    }
  }

  // Clear search history
  Future<void> clearSearchHistory() async {
    try {
      await searchUseCase.clearSearchHistory();
      _searchHistory = [];
      notifyListeners();
    } catch (e) {
      print('Error clearing search history: $e');
    }
  }

  // // Search products
  // Future<void> searchProducts(String query) async {
  //   if (query.isEmpty) return;

  //   setLoading(true);
  //   _currentQuery = query;

  //   try {
  //     _searchResults = await searchUseCase.searchProducts(query);
  //     await addToSearchHistory(query); // Add to history
  //     notifyListeners();
  //   } catch (e) {
  //     print('Error searching products: $e');
  //     _searchResults = ProductEntity(products: []);
  //     notifyListeners();
  //   } finally {
  //     setLoading(false);
  //   }
  // }

  // Clear search results
  void clearSearchResults() {
    _searchResults = ProductEntity(products: []);
    _currentQuery = '';
    notifyListeners();
  }

  // Clear suggestions
  void clearSearchSuggestions() {
    _searchSuggestions = [];
    notifyListeners();
  }

  // Thêm method này vào SearchViewModel
  Future<void> removeFromSearchHistory(String query) async {
    try {
      await searchUseCase.removeFromSearchHistory(query);
      await loadSearchHistory(); // Refresh historyRefresh lại danh sách
      notifyListeners();
    } catch (e) {
      print('Error removing from search history: $e');
    }
  }

  void testConnection() {
    // Placeholder for testing connection logic
    debugPrint(
      '\n=============================\n'
      '🚀 SearchViewModel connected!\n'
      '=============================\n',
    );
    // Implement actual connection test logic here if needed
  }

  @override
  void dispose() {
    try {
      // Clear cached data
      _searchHistory.clear();
      _searchSuggestions.clear();
      _searchResults = ProductEntity(products: []);
      _currentQuery = '';

      print('SearchViewModel disposed successfully');
    } catch (e) {
      print('Error disposing SearchViewModel: $e');
    } finally {
      super.dispose();
    }
  }
}
