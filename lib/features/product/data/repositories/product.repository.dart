import 'package:vnb_ban_hang/features/product/data/models/brand_product.model.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/product/data/services/product.service.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/brand_product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_detail.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_rating.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/repositories/product.repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductService productService;

  ProductRepositoryImpl({required this.productService});

  @override
  Future<ProductEntity> fetchProducts() async {
    final products = await productService.fetchProducts();
    return ProductEntity(products: products);
  }

  @override
  Future<ProductEntity>? fetchTypeProducts({String? type, String? brand}) {
    final products = productService.fetchTypeProducts(type: type, brand: brand);
    return products.then((productList) => ProductEntity(products: productList));
  }

  @override
  Future<ProductEntity>? fetchAllProducts() async {
    final products = await productService.fetchAllProducts();
    return ProductEntity(products: products);
  }

  @override
  Future<ProductEntity>? fetchClothesProducts() {
    // TODO: implement fetchClothesProducts
    throw UnimplementedError();
  }

  @override
  Future<ProductEntity>? fetchSaleProducts() async {
    final products = await productService.fetchSaleProducts();
    return ProductEntity(products: products);
  }

  @override
  Future<ProductDetailEntity>? fetchProductDetail({String? id}) async {
    final productDetail = await productService.fetchProductDetail(id: id);
    return ProductDetailEntity(productDetail: productDetail);
  }

  @override
  Future<ProductEntity>? fetchRacketProducts() {
    // TODO: implement fetchRacketProducts
    throw UnimplementedError();
  }

  @override
  Future<ProductEntity>? fetchShoesProducts() {
    // TODO: implement fetchShoesProducts
    throw UnimplementedError();
  }

  @override
  Future<ProductEntity>? fetchBrandProducts(String branch) {
    final productModel = productService.fetchBrandProducts(branch);
    return productModel.then(
      (productList) => ProductEntity(products: productList),
    );
  }

  @override
  Future<BrandProductEntity> fetchPopularBrandCollection() {
    final allProduct = productService.fetchProducts();

    return allProduct.then((products) {
      final Map<String, List<ProductModel>> brandMap = {};

      for (var product in products) {
        if (product.brands == null || product.brands!.isEmpty) continue;
        final brand = product.brands?.first ?? 'Unknown';
        print("Brand: $brand, Product: ${product.name}");
        // Group products by brand
        brandMap.putIfAbsent(brand, () => []).add(product);
      }

      final brandProducts = brandMap.entries.map((entry) {
        return BrandProduct(brandName: entry.key, products: entry.value);
      }).toList();

      return BrandProductEntity(brandProducts: brandProducts);
    });
  }

  @override
  Future<ProductRatingEntity>? fetchProductRating(String idProduct) async {
    final productRatingModel = await productService.fetchProductRating(
      idProduct,
    );
    return ProductRatingEntity(info: productRatingModel);
  }
}
