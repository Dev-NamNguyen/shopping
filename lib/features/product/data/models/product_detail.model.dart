import 'package:vnb_ban_hang/features/product/data/models/product_specifiaction.model.dart';
import 'package:vnb_ban_hang/features/product/data/models/variant_product.model.dart';

class ProductDetailModel {
  final String name;
  final double price;
  final double oldPrice;
  final int discountPercent;
  final String status;
  final String brand;
  final String sku;
  final String mainImageUTL;
  final List<String> thumbNailsURLs;
  final String description;
  final String? type;
  final ProductSpecificationModel specification;
  final Map<String, String>? specificationMap;
  final List<VariantProductModel>? variantProducts;
  final List<String>? promotions;

  ProductDetailModel({
    this.name = "",
    this.price = 0.0,
    this.oldPrice = 0.0,
    this.discountPercent = 0,
    this.status = "",
    this.brand = "",
    this.sku = "",
    this.mainImageUTL = "",
    this.thumbNailsURLs = const [],
    this.description = "",
    this.variantProducts,
    this.specificationMap,
    this.type,
    this.promotions,
    required this.specification,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    final specs = json['specs'] as Map<String, dynamic>?;
    return ProductDetailModel(
      name: json['name'] as String? ?? "",
      price: (json['price'] as int? ?? 0).toDouble(),
      oldPrice: (json['oldPrice'] as int? ?? 0).toDouble(),
      discountPercent: json['discountPercent'] as int? ?? 0,
      status: json['status'] as String? ?? "",
      brand: json['brand'] as String? ?? "",
      sku: json['sku'] as String? ?? "",
      mainImageUTL: json['mainImage'] as String? ?? "",
      thumbNailsURLs: (json['thumbnailList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      description: json['description'] as String? ?? "",
      variantProducts: json['variants'] != null
          ? (json['variants'] as List<dynamic>)
              .map(
                (e) => VariantProductModel.fromJson(e as Map<String, dynamic>),
              )
              .toList()
          : null,
      specificationMap: specs?.map(
        (key, value) => MapEntry(key, value as String),
      ),
      promotions: (json['promotions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      type: json['type'] as String?,
      specification: ProductSpecificationModel(
        level: specs != null ? specs['level'] as String? ?? "" : "",
        content: specs != null ? specs['content'] as String? ?? "" : "",
        style: specs != null ? specs['style'] as String? ?? "" : "",
        hardness: specs != null ? specs['hardness'] as String? ?? "" : "",
        balance: specs != null ? specs['balance'] as String? ?? "" : "",
        weight: specs != null ? specs['weight'] as String? ?? "" : "",
      ),
    );
  }
  @override
  String toString() {
    return "ProductDetailModel: {"
        ", variantProducts: ${variantProducts?.map((v) => v.toString()).join(', ')}"
        "}";
  }
}
