import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';

class FlashSaleProduct extends ProductModel {
  // final String id;
  // final String name;
  // final String imageUrl;
  // final double originalPrice;
  // final double salePrice;

  // final int stock;
  // final int sold;
  // final DateTime startTime;
  // final DateTime endTime;
  final String category;
  // final bool isActive;
  // final String? infoDirectUrl;

  FlashSaleProduct({
    // super.id,
    super.name,
    super.price,
    super.oldPrice,
    // super.discount,
    super.imageUrl,
    super.link,
    super.brands,
    this.category = "",
  });

  factory FlashSaleProduct.fromJson(dynamic json) {
    return FlashSaleProduct(
      // id: json['id'] as String?,
      name: json['name'] as String?,
      // price: json['price'] is double
      //     ? double.tryParse(json['price'])
      //     : (json['price'] is int ? (json['price'] as int).toDouble() : null),
      // oldPrice: json['old_price'] is double
      //     ? double.tryParse(json['old_price'])
      //     : (json['old_price'] is int
      //         ? (json['old_price'] as int).toDouble()
      //         : null),
      price: (json['price'] as int? ?? 0).toDouble(),
      oldPrice: (json['old_price'] as int? ?? 0).toDouble(),
      // discount: json['discount'] is int
      //     ? json['discount'] as int
      //     : (json['discount'] is String
      //         ? int.tryParse(json['discount'])
      //         : null),
      imageUrl: json['image'] as String?,
      link: json['link'] as String?,
      brands:
          (json['brands'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'original_price': price,
      'sale_price': price, // Assuming sale price is same as price for now
      'stock': 0, // Placeholder, should be set based on actual stock
      'sold': 0, // Placeholder, should be set based on actual sold count
      'start_time': DateTime.now().toIso8601String(), // Placeholder, should
      'end_time': DateTime.now()
          .add(const Duration(days: 1))
          .toIso8601String(), // Placeholder, should be set based on actual end time
    };
  }

  static List<FlashSaleProduct> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((json) => FlashSaleProduct.fromJson(json)).toList();
  }

  //   double get discountAmount => originalPrice - salePrice;

  //   bool get isExpired => DateTime.now().isAfter(endTime);

  //   bool get hasStarted => DateTime.now().isAfter(startTime);

  //   bool get isAvailable => isActive && hasStarted && !isExpired && stock > 0;

  //   int get remainingStock => stock - sold;

  //   int get discountPercent => (discountAmount / originalPrice * 100).round();

  //   double get soldPercentage => stock > 0 ? (sold / stock) * 100 : 0;
  // }
}
