import 'dart:convert';

/// Order / Product rating model
/// If [productId] is null => overall order rating
class OrderRatingModel {
  final String id;
  final String orderId;
  final String? productId; // optional for product-specific rating
  final int stars; // 1..5
  final String comment;
  final String userId;
  final DateTime createdAt;

  const OrderRatingModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.stars,
    required this.comment,
    required this.userId,
    required this.createdAt,
  });

  OrderRatingModel copyWith({
    String? id,
    String? orderId,
    String? productId,
    int? stars,
    String? comment,
    String? userId,
    DateTime? createdAt,
  }) =>
      OrderRatingModel(
        id: id ?? this.id,
        orderId: orderId ?? this.orderId,
        productId: productId ?? this.productId,
        stars: stars ?? this.stars,
        comment: comment ?? this.comment,
        userId: userId ?? this.userId,
        createdAt: createdAt ?? this.createdAt,
      );

  factory OrderRatingModel.fromJson(Map<String, dynamic> json) {
    return OrderRatingModel(
      id: json['id']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? '',
      productId: json['productId']?.toString(),
      stars: (json['stars'] is String)
          ? int.tryParse(json['stars']) ?? 0
          : (json['stars'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      createdAt: _parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderId': orderId,
        if (productId != null) 'productId': productId,
        'stars': stars,
        'comment': comment,
        'userId': userId,
        'createdAt': createdAt.toIso8601String(),
      };

  static DateTime _parseDate(dynamic raw) {
    if (raw == null) return DateTime.now();
    if (raw is int) {
      return DateTime.fromMillisecondsSinceEpoch(raw);
    }
    if (raw is String) {
      // Try parse ISO or fallback
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    return DateTime.now();
  }

  @override
  String toString() => jsonEncode(toJson());
}
