import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/order/data/models/order_rating.model.dart';
import 'package:vnb_ban_hang/features/order/data/services/order.service.dart';

class OrderRatingViewModel with ChangeNotifier {
  final OrderService _orderService;
  OrderRatingViewModel(this._orderService);

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  final Map<String, List<OrderRatingModel>> _ratingsByOrder = {};
  final Map<String, OrderRatingModel?> _overallByOrder = {};

  List<OrderRatingModel> ratingsFor(String orderId) =>
      _ratingsByOrder[orderId] ?? [];
  OrderRatingModel? overallFor(String orderId) => _overallByOrder[orderId];

  Future<void> loadOrderRatings(String orderId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final list = await _orderService.getRatingsByOrder(orderId);
      _ratingsByOrder[orderId] =
          list.where((r) => r.productId != null).toList();
      _overallByOrder[orderId] = list.firstWhere(
        (r) => r.productId == null,
        orElse: () => OrderRatingModel(
          id: '',
          orderId: orderId,
          productId: null,
          stars: 0,
          comment: '',
          userId: '',
          createdAt: DateTime.now(),
        ),
      );
      if (_overallByOrder[orderId]?.stars == 0) {
        _overallByOrder[orderId] = null; // treat dummy as null
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<OrderRatingModel?> submitOverall({
    required String orderId,
    required int stars,
    required String comment,
    required String userId,
  }) async {
    try {
      final result = await _orderService.submitOverallOrderRating(
        orderId: orderId,
        stars: stars,
        comment: comment,
        userId: userId,
      );
      _overallByOrder[orderId] = result;
      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<OrderRatingModel?> submitProduct({
    required String orderId,
    required String productId,
    required int stars,
    required String comment,
    required String userId,
  }) async {
    try {
      final result = await _orderService.submitProductRating(
        orderId: orderId,
        productId: productId,
        stars: stars,
        comment: comment,
        userId: userId,
      );
      final list = _ratingsByOrder[orderId] ?? [];
      final index = list.indexWhere((r) => r.productId == productId);
      if (index >= 0) {
        list[index] = result;
      } else {
        list.add(result);
      }
      _ratingsByOrder[orderId] = list;
      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
