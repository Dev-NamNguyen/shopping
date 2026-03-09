class ProductRatingModel {
  final String score;
  final List<RatingItemModel> items;

  ProductRatingModel({
    required this.score,
    required this.items,
  });

  factory ProductRatingModel.fromJson(Map<String, dynamic> json) {
    return ProductRatingModel(
      score: json['score'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => RatingItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  String get total => items.length.toString();
  double get averageRating {
    if (items.isEmpty) return 0.0;
    final totalRating = items.fold<int>(0, (sum, item) => sum + item.rating);
    return totalRating / items.length;
  }
}

class RatingItemModel {
  final String name;
  final String date;
  final int rating;
  final String comment;

  RatingItemModel({
    required this.name,
    required this.date,
    required this.rating,
    required this.comment,
  });

  factory RatingItemModel.fromJson(Map<String, dynamic> json) {
    return RatingItemModel(
      name: json['name'] as String? ?? '',
      date: json['date'] as String? ?? '',
      rating: json['rating'] as int? ?? 0,
      comment: json['comment'] as String? ?? '',
    );
  }
}
