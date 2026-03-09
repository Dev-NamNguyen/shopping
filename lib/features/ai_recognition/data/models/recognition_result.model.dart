class RecognitionResult {
  final String label;
  final double confidence;
  final String category;
  final List<String> suggestedProducts;
  final String? detectedBrand;
  final String? brandCountry;

  RecognitionResult({
    required this.label,
    required this.confidence,
    required this.category,
    required this.suggestedProducts,
    this.detectedBrand,
    this.brandCountry,
  });

  factory RecognitionResult.fromJson(Map<String, dynamic> json) {
    return RecognitionResult(
      label: json['label'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      category: json['category'] ?? '',
      suggestedProducts: List<String>.from(json['suggestedProducts'] ?? []),
      detectedBrand: json['detectedBrand'],
      brandCountry: json['brandCountry'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'confidence': confidence,
      'category': category,
      'suggestedProducts': suggestedProducts,
      'detectedBrand': detectedBrand,
      'brandCountry': brandCountry,
    };
  }

  @override
  String toString() {
    return 'RecognitionResult(label: $label, confidence: $confidence, category: $category)';
  }
}

// Enum cho sport equipment categories
enum SportCategory {
  racket,
  shoes,
  apparel,
  accessories,
  unknown,
}

extension SportCategoryExtension on SportCategory {
  String get displayName {
    switch (this) {
      case SportCategory.racket:
        return 'Vợt';
      case SportCategory.shoes:
        return 'Giày';
      case SportCategory.apparel:
        return 'Quần áo';
      case SportCategory.accessories:
        return 'Phụ kiện';
      case SportCategory.unknown:
        return 'Không xác định';
    }
  }

  String get key {
    switch (this) {
      case SportCategory.racket:
        return 'racket';
      case SportCategory.shoes:
        return 'shoes';
      case SportCategory.apparel:
        return 'tee-shirt';
      case SportCategory.accessories:
        return 'accessories';
      case SportCategory.unknown:
        return 'unknown';
    }
  }
}
