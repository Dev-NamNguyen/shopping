import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/environment/environment.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/product/data/models/product_detail.model.dart';
import 'package:vnb_ban_hang/features/product/data/models/product_rating.model.dart';
import 'package:vnb_ban_hang/features/product/presentation/utils/utils.dart';

class ProductService {
  final BaseApiServices apiServices;

  ProductService(this.apiServices);
  // This class can be used to implement product-related services
  // such as fetching product data, managing product state, etc.

  // Example method to fetch products
  Future<List<ProductModel>> fetchProducts() async {
    try {
      return await apiServices
          .getApiResponse("${Environment.apiBaseURL}/vnbProducts")
          .then((response) {
        print(
          "🚀 ~ ProductService ~ Future<List<ProductModel>>fetchProducts ~ response: ${response['products']}",
        );
        // Giả sử response['products'] đã là List
        final List<dynamic> productList = response['products'] as List<dynamic>;
        return ProductModel.fromJsonList(productList);
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch products: $error');
      });
    } catch (e) {
      throw Exception('Failed to load products from JSON: $e');
    }
  }

  Future<List<ProductModel>> fetchAllProducts() async {
    try {
      return await apiServices
          .getApiResponse(Environment.apiBaseURL + ConstantsApp.getAllProduct)
          .then((response) {
        // Giả sử response['products'] đã là List
        final List<dynamic> productList = response['products'] as List<dynamic>;
        return ProductModel.fromJsonList(productList);
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch products: $error');
      });
    } catch (e) {
      throw Exception('Failed to load products from JSON: $e');
    }
  }

  Future<List<ProductModel>> fetchTypeProducts({
    String? type,
    String? brand,
  }) async {
    final String endPoint = generateApiPoint(type: type, brand: brand);

    if (endPoint.isEmpty) {
      throw Exception('Invalid type or branch provided');
    }
    // This method can be used to fetch products by type or branch
    try {
      return await apiServices
          .getApiResponse(
        "${Environment.apiLocalURL}/vnbProducts/type?typeSport=$type&brand=$brand",
      )
          .then((response) {
        // Giả sử response['products'] đã là List
        final List<dynamic> productList = response['products'] as List<dynamic>;
        return ProductModel.fromJsonList(productList);
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch products: $error');
      });
    } catch (e) {
      throw Exception('Failed to load products from JSON: $e');
    }
  }

  Future<List<ProductModel>> fetchSaleProducts() async {
    try {
      return await apiServices
          .getApiResponse("${Environment.apiBaseURL}/safe_products.json")
          .then((response) {
        // Giả sử response['products'] đã là List
        final List<dynamic> productList = response['products'] as List<dynamic>;
        return ProductModel.fromJsonList(productList);
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch products: $error');
      });
    } catch (e) {
      throw Exception('Failed to load products from JSON: $e');
    }
  }

  Future<ProductDetailModel> fetchProductDetail({String? id}) async {
    try {
      return await apiServices
          .postApiResponse("${Environment.apiBaseURL}/product", {
        'url': "https://shopvnb.com/$id",
      }).then((response) {
        return ProductDetailModel.fromJson(response);
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch products: $error');
      });
    } catch (e) {
      throw Exception('Failed to load products from JSON: $e');
    }
  }

  Future<List<ProductModel>> fetchBrandProducts(String brandName) async {
    print(
      "🚀 ~ ProductService ~ Future<List<ProductModel>>fetchBrandProducts ~ brandName: ${brandName}",
    );
    try {
      return await apiServices
          .getApiResponse(
        '${Environment.apiLocalURL}/vnbProducts/type?brand=$brandName',
      )
          .then((value) {
        return ProductModel.fromJsonList(
          value['products'] as List<dynamic>,
        );
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch products: $error');
      });
    } catch (e) {
      throw Exception('Failed to load products from JSON: $e');
    }
  }

  Future<ProductRatingModel> fetchProductRating(String idProduct) async {
    try {
      return await apiServices
          .getApiResponse(
        "${Environment.apiBaseURL}/vnbProduct/ratings?id=$idProduct",
      )
          .then((response) {
        return ProductRatingModel.fromJson(response);
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch product rating: $error');
      });
    } catch (e) {
      throw Exception('Failed to load product rating: $e');
    }
  }

  void dispose() {
    try {
      // Clean up any cached data or resources
      print('ProductService disposed successfully');
    } catch (e) {
      print('Error disposing ProductService: $e');
    }
  }
}
