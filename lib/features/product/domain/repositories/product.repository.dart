import 'package:vnb_ban_hang/features/product/domain/entities/brand_product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_detail.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_rating.entity.dart';

abstract class ProductRepository {
  Future<ProductEntity>? fetchProducts();
  Future<ProductEntity>? fetchTypeProducts({String? type, String? brand});
  Future<ProductEntity>? fetchAllProducts();
  Future<ProductEntity>? fetchShoesProducts();
  Future<ProductEntity>? fetchClothesProducts();
  Future<ProductEntity>? fetchRacketProducts();
  Future<ProductDetailEntity>? fetchProductDetail({String? id});
  Future<ProductEntity>? fetchSaleProducts();
  Future<ProductEntity>? fetchBrandProducts(String branch);
  Future<BrandProductEntity>? fetchPopularBrandCollection();
  Future<ProductRatingEntity>? fetchProductRating(String idProduct);
}
