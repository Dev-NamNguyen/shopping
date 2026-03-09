import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/environment/environment.dart';
import 'package:vnb_ban_hang/features/order/data/models/create_order.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/order_rating.model.dart';

class OrderService {
  final BaseApiServices _apiServices;
  OrderService(this._apiServices);

  Future<List<OrderModel>?> getOrders(String userId) async {
    try {
      final response = await _apiServices.getApiResponse(
        '${Environment.apiBaseURL}/order/orders',
        queries: {'userId': userId},
      );
      // Normalize payload: some APIs return list directly, others wrap in { data: [...] }
      final dynamic payload =
          (response is Map<String, dynamic>) ? response['data'] : response;

      if (payload is List) {
        // Ensure the list is strongly typed as List<OrderModel>
        final orders = payload
            .map<OrderModel>(
              (item) => OrderModel.fromJson(
                item is Map<String, dynamic>
                    ? item
                    : Map<String, dynamic>.from(item),
              ),
            )
            .toList();
        return orders;
      }
      throw Exception('Invalid orders response format');
    } catch (e) {
      throw Exception('Failed to fetch orders: $e');
    }
  }

  Future<bool> createOrder(CreateOrderModel order) async {
    try {
      final response = await _apiServices.postApiResponse(
        '${Environment.apiBaseURL}/order/create',
        order.toJson(),
      );
      if (response['success'] == true) {
        return true;
      } else {
        throw Exception('Failed to create order: ${response['message']}');
      }
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  Future<bool> upgradeOrderStatus(String orderId) async {
    try {
      final response = await _apiServices.putApiResponse(
        '${Environment.apiBaseURL}/order/updateStatus',
        queries: {'orderId': orderId},
      );

      if (response['success'] == true) {
        return true;
      } else {
        throw Exception(
          'Failed to upgrade order status: ${response['message']}',
        );
      }
    } catch (e) {
      throw Exception('Failed to upgrade order status: $e');
    }
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final response = await _apiServices.getApiResponse(
        '${Environment.apiBaseURL}/order',
        queries: {'orderId': orderId},
      );
      if (response is Map<String, dynamic>) {
        return OrderModel.fromJson(response);
      }
      throw Exception('Invalid order response format');
    } catch (e) {
      throw Exception('Failed to fetch order: $e');
    }
  }

  // Guest lookup: fetch order by orderId + phone without auth
  Future<OrderModel?> getOrderByIdForGuest({
    String? orderId,
    String? phone,
  }) async {
    try {
      final response = await _apiServices.getApiResponse(
        '${Environment.apiBaseURL}/order/lookupOrder',
        queries: {'orderId': orderId ?? '', 'phone': phone ?? ''},
      );

      print("🚀 ~ response lookupOrder payload: $response");

      if (response is Map<String, dynamic>) {
        final data = response['data'] as Map<String, dynamic>? ?? response;
        return OrderModel.fromJson(data);
      }

      throw Exception('Invalid order lookup response');
    } catch (e) {
      throw Exception('Failed to lookup order: $e');
    }
  }

  Future<OrderRatingModel> submitOverallOrderRating({
    required String orderId,
    required int stars,
    required String comment,
    required String userId,
  }) async {
    try {
      final body = {
        'orderId': orderId,
        'stars': stars,
        'comment': comment,
        'userId': userId,
      };
      final response = await _apiServices.postApiResponse(
        '${Environment.apiBaseURL}/order/rating/overall',
        body,
      );
      if (response is Map<String, dynamic>) {
        final data = response['data'] as Map<String, dynamic>? ?? response;
        return OrderRatingModel.fromJson(data);
      }
      throw Exception('Invalid overall rating response');
    } catch (e) {
      throw Exception('Failed to submit overall rating: $e');
    }
  }

  Future<OrderRatingModel> submitProductRating({
    required String orderId,
    required String productId,
    required int stars,
    required String comment,
    required String userId,
  }) async {
    try {
      final body = {
        'orderId': orderId,
        'productId': productId,
        'stars': stars,
        'comment': comment,
        'userId': userId,
      };
      final response = await _apiServices.postApiResponse(
        '${Environment.apiBaseURL}/order/rating/product',
        body,
      );
      if (response is Map<String, dynamic>) {
        final data = response['data'] as Map<String, dynamic>? ?? response;
        return OrderRatingModel.fromJson(data);
      }
      throw Exception('Invalid product rating response');
    } catch (e) {
      throw Exception('Failed to submit product rating: $e');
    }
  }

  Future<List<OrderRatingModel>> getRatingsByOrder(String orderId) async {
    try {
      final response = await _apiServices.getApiResponse(
        '${Environment.apiBaseURL}/order/rating',
        queries: {'orderId': orderId},
      );
      final dynamic payload =
          (response is Map<String, dynamic>) ? response['data'] : response;
      if (payload is List) {
        return payload
            .map<OrderRatingModel>(
              (e) => OrderRatingModel.fromJson(
                e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e),
              ),
            )
            .toList();
      }
      throw Exception('Invalid ratings response format');
    } catch (e) {
      throw Exception('Failed to fetch order ratings: $e');
    }
  }

  Future<Map<String, dynamic>> getOrderRatingSummary(String orderId) async {
    try {
      final response = await _apiServices.getApiResponse(
        '${Environment.apiBaseURL}/order/rating/summary',
        queries: {'orderId': orderId},
      );
      if (response is Map<String, dynamic>) {
        return response['data'] as Map<String, dynamic>? ?? response;
      }
      throw Exception('Invalid rating summary response');
    } catch (e) {
      throw Exception('Failed to fetch rating summary: $e');
    }
  }
}
