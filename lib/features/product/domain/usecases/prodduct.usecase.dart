import 'package:vnb_ban_hang/features/product/domain/entities/brand_product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_detail.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_rating.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/repositories/product.repository.dart';

class ProductUseCase {
  final ProductRepository productRepository;
  ProductUseCase({required this.productRepository});

  Future<ProductEntity> fetchProducts() async {
    // Fetch products from the repository
    try {
      final products = await productRepository.fetchProducts();
      return products!;
    } catch (e) {
      // Handle any errors that occur during the fetch
      throw ('Error fetching products: $e');
    }
  }

  Future<ProductEntity> fetchTypeProducts({
    String type = '',
    String brand = '',
  }) async {
    // Fetch products by type from the repository
    try {
      final products = await productRepository.fetchTypeProducts(
        type: type,
        brand: brand,
      );
      return products!;
    } catch (e) {
      // Handle any errors that occur during the fetch
      throw ('Error fetching type products: $e');
    }
  }

  Future<ProductDetailEntity> fetchProductDetail({String? idProduct}) async {
    // Fetch product details from the repository
    try {
      final productDetail = await productRepository.fetchProductDetail(
        id: idProduct,
      );
      return productDetail!;
    } catch (e) {
      // Handle any errors that occur during the fetch
      throw ('Error fetching product detail: $e');
    }
  }

  Future<ProductEntity> fetchSaleProducts() async {
    try {
      final products = await productRepository.fetchSaleProducts();
      return products!;
    } catch (e) {
      // Handle any errors that occur during the fetch
      throw ('Error fetching sale products: $e');
    }
  }

  Future<ProductEntity> fetchBrandProducts(String branch) async {
    // Fetch products by branch from the repository
    try {
      final products = await productRepository.fetchBrandProducts(branch);
      return products!;
    } catch (e) {
      // Handle any errors that occur during the fetch
      throw ('Error fetching branch products: $e');
    }
  }

  Future<BrandProductEntity?> fetchPopularBrandCollection() async {
    // Fetch popular brand collections from the repository
    try {
      // final brandProducts =
      //     await productRepository.fetchPopularBrandCollection();
      return await productRepository.fetchPopularBrandCollection();
    } catch (e) {
      // Handle any errors that occur during the fetch
      throw ('Error fetching popular brand collection: $e');
    }
  }

  Future<ProductRatingEntity?> fetchProductRating(String idProduct) async {
    return await productRepository.fetchProductRating(idProduct);
  }
}
