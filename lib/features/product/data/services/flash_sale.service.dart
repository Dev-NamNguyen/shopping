import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/data/network/network_api_services.dart';
import '../models/flash_sale_product.model.dart';

class FlashSaleService {
  // Replace with your actual API
  final BaseApiServices apiServices = NetworkApiServices();

  // Fetch flash sale products from API
  Future<List<FlashSaleProduct>> getFlashSaleProducts() async {
    // try {
    //   await apiServices
    //       .getApiResponse("${ConstantsApp.baseUrl}/vnbProducts/saleOff")
    //       .then((res) => {
    //         final List<dynamic> productList = res['products'] as List<dynamic>;
    //         return FlashSaleProduct.fromJsonList(productList);
    //         //  List<dynamic> productList = res['products'] as List<dynamic>;
    //         //   return ProductModel.fromJsonList(productList);
    //         //   final List<dynamic> products = response['products'] ?? [];

    //         //   return products
    //         //       .map((json) => FlashSaleProduct.fromJson(json))
    //         //       .where((product) => product.isAvailable)
    //         //       .toList();
    //       })
    //       .onError((error, stackTrace) {
    //     throw Exception('Failed to fetch products: $error');
    //   });
    // } catch (e) {
    //   print('Error fetching flash sale products: $e');
    //   // Return mock data for development
    //   return _getMockFlashSaleProducts();
    // }

    try {
      return await apiServices
          .getApiResponse("${ConstantsApp.baseUrl}/vnbProducts/saleOff")
          .then((response) {
        // Giả sử response['products'] đã là List
        final List<dynamic> productList = response['products'] as List<dynamic>;
        return FlashSaleProduct.fromJsonList(productList);
      }).onError((error, stackTrace) {
        print('Error fetching flash sale products: $error');
        throw Exception('Failed to fetch flash sale products: $error');
      });
    } catch (e) {
      print('Error fetching flash sale products: $e');
      throw Exception('Failed to load flash sale products from JSON: $e');
    }
  }

  // Get flash sale products by category
  Future<List<FlashSaleProduct>> getFlashSaleByCategory(String category) async {
    final allProducts = await getFlashSaleProducts();
    return allProducts
        .where(
          (product) =>
              product.category.toLowerCase().contains(category.toLowerCase()),
        )
        .toList();
  }

  // Get single flash sale product
  static Future<FlashSaleProduct?> getFlashSaleProduct(String id) async {
    try {
      final response = await http.get(
        Uri.parse('${ConstantsApp.baseUrl}/flash-sale/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return FlashSaleProduct.fromJson(data);
      }
    } catch (e) {
      print('Error fetching flash sale product: $e');
    }
    return null;
  }
}
