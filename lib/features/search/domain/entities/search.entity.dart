class SearchSuggestion {
  final String title;
  final String category;
  final int productCount;

  SearchSuggestion({
    required this.title,
    this.category = '',
    this.productCount = 0,
  });
}

class SearchEntity {
  final List<SearchSuggestion> suggestions;
  final List<String> searchHistory;
  final List<String> trendingKeywords;

  SearchEntity({
    required this.suggestions,
    required this.searchHistory,
    required this.trendingKeywords,
  });
}
