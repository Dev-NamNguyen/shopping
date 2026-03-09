import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/search/domain/entities/search.entity.dart';
import 'package:vnb_ban_hang/features/search/domain/repositories/search.repository.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';

class SearchUseCase {
  final SearchRepository searchRepository;
  final SearchEntity searchEntity = SearchEntity(
    suggestions: [],
    searchHistory: [],
    trendingKeywords: [],
  );

  ProductEntity? productEntity;

  // Từ khóa loại sản phẩm
  static const Map<String, List<String>> productCategories = {
    'giày': ['giày', 'shoes', 'dép'],
    'vợt': ['vợt', 'racket'],
    'áo': ['áo', 'shirt'],
    'quần': ['quần', 'shorts', 'pants'],
    'túi': ['túi', 'bag', 'balo'],
    'dây': ['dây', 'string'],
    'bóng': ['bóng', 'ball'],
    'tất': ['tất', 'sock'],
  };

  SearchUseCase({required this.searchRepository});

  Future<void> getProducts() async {
    try {
      productEntity = await searchRepository.getProducts();
    } catch (e) {
      throw ('Error fetching products: $e');
    }
  }

  Future<List<ProductModel>> getSearchSuggestions({String? query}) async {
    try {
      // Nếu query rỗng, trả về 10 sản phẩm đầu tiên
      if (query?.isEmpty ?? true) {
        return productEntity?.products.take(40).toList() ?? [];
      }

      // Tách query thành các từ
      List<String> searchTerms = _splitQuery(query!);

      // Phân loại từ khóa
      final classifiedTerms = _classifySearchTerms(searchTerms);

      List<ProductModel> results = productEntity?.products ?? [];

      // Bước 1: Lọc theo loại sản phẩm (nếu có)
      if (classifiedTerms['categories']!.isNotEmpty) {
        results = _filterByCategories(results, classifiedTerms['categories']!);
      }

      // Bước 2: Lọc theo từ khóa khác
      for (String term in classifiedTerms['others']!) {
        results = _filterByTerm(results, term);
        if (results.isEmpty) break;
      }

      return results;
    } catch (e) {
      throw ('Error fetching search suggestions: $e');
    }
  }

  // Phân loại từ khóa
  Map<String, List<String>> _classifySearchTerms(List<String> searchTerms) {
    List<String> categoryTerms = [];
    List<String> otherTerms = [];

    for (String term in searchTerms) {
      bool isCategory = false;

      // Kiểm tra có phải từ khóa loại sản phẩm không
      for (String category in productCategories.keys) {
        if (productCategories[category]!.contains(term)) {
          categoryTerms.add(category);
          isCategory = true;
          break;
        }
      }

      if (!isCategory) {
        otherTerms.add(term);
      }
    }

    return {
      'categories': categoryTerms.toSet().toList(), // Loại bỏ duplicate
      'others': otherTerms,
    };
  }

  // Lọc theo loại sản phẩm
  List<ProductModel> _filterByCategories(
    List<ProductModel> products,
    List<String> categories,
  ) {
    Set<ProductModel> matchedProducts = {};

    for (String category in categories) {
      List<String> keywords = productCategories[category] ?? [];

      for (ProductModel product in products) {
        final productName = product.name?.toLowerCase() ?? '';

        // Kiểm tra sản phẩm có chứa từ khóa của category không
        for (String keyword in keywords) {
          if (productName.contains(keyword)) {
            matchedProducts.add(product);
            break;
          }
        }
      }
    }

    return matchedProducts.toList();
  }

  // Lọc theo từ khóa
  List<ProductModel> _filterByTerm(List<ProductModel> products, String term) {
    return products.where((product) {
      final productName = product.name?.toLowerCase() ?? '';
      return productName.contains(term);
    }).toList();
  }

  // Tách query thành từ
  List<String> _splitQuery(String query) {
    return query
        .toLowerCase()
        .trim()
        .split(RegExp(r'\s+'))
        .where((term) => term.isNotEmpty && term.length > 1)
        .toList();
  }

  // Search với scoring đơn giản
  Future<List<ProductModel>> searchWithScoring({String? query}) async {
    if (query?.isEmpty ?? true) {
      return productEntity?.products.take(10).toList() ?? [];
    }

    List<ProductModel> allProducts = productEntity?.products ?? [];
    Map<ProductModel, double> scores = {};

    for (ProductModel product in allProducts) {
      double score = _calculateScore(product, query!);
      if (score > 0) {
        scores[product] = score;
      }
    }

    // Sắp xếp theo điểm
    var sortedProducts = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedProducts.map((entry) => entry.key).toList();
  }

  // Tính điểm đơn giản
  double _calculateScore(ProductModel product, String query) {
    final productName = product.name?.toLowerCase() ?? '';
    final queryLower = query.toLowerCase();
    double score = 0.0;

    // Khớp hoàn toàn = điểm cao nhất
    if (productName.contains(queryLower)) {
      score += 100.0;
    }

    // Khớp từ đầu = điểm cao
    if (productName.startsWith(queryLower)) {
      score += 50.0;
    }

    // Tính điểm theo số từ khớp
    List<String> queryWords = _splitQuery(query);
    for (String word in queryWords) {
      if (productName.contains(word)) {
        score += 10.0;
      }
    }

    return score;
  }

  // Lấy gợi ý từ khóa
  Future<List<String>> getKeywordSuggestions(String query) async {
    if (query.length < 2) return [];

    Set<String> suggestions = {};
    List<ProductModel> allProducts = productEntity?.products ?? [];

    for (ProductModel product in allProducts) {
      if (product.name != null) {
        final name = product.name!.toLowerCase();

        // Nếu tên sản phẩm chứa query, thêm vào gợi ý
        if (name.contains(query.toLowerCase())) {
          suggestions.add(product.name!);
        }

        // Thêm các từ bắt đầu bằng query
        List<String> words = name.split(' ');
        for (String word in words) {
          if (word.startsWith(query.toLowerCase()) &&
              word.length > query.length) {
            suggestions.add(word);
          }
        }
      }
    }

    return suggestions.take(8).toList();
  }

  // Future<List<String>> getTrendingKeywords() async {
  //   try {
  //     final trending = await searchRepository.getTrendingKeywords();
  //     return trending;
  //   } catch (e) {
  //     throw ('Error fetching trending keywords: $e');
  //   }
  // }

  Future<List<String>> getSearchHistory() async {
    try {
      final history = await searchRepository.getSearchHistory();
      return history;
    } catch (e) {
      throw ('Error fetching search history: $e');
    }
  }

  Future<void> addToSearchHistory(String query) async {
    try {
      await searchRepository.addToSearchHistory(query);
    } catch (e) {
      throw ('Error adding to search history: $e');
    }
  }

  Future<void> clearSearchHistory() async {
    try {
      await searchRepository.clearSearchHistory();
    } catch (e) {
      throw ('Error clearing search history: $e');
    }
  }

  // Future<ProductEntity> searchProducts(String query) async {
  //   try {
  //     final products = await searchRepository.searchProducts(query);
  //     return products;
  //   } catch (e) {
  //     throw ('Error searching products: $e');
  //   }
  // }

  Future<void> removeFromSearchHistory(String query) async {
    try {
      await searchRepository.removeFromSearchHistory(query);
    } catch (e) {
      throw ('Error removing from search history: $e');
    }
  }
}
