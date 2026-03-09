import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/auth/data/models/temp_user.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/create_order.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/domain/usecases/order.usecase.dart';

class OrderViewModel with ChangeNotifier {
  final OrderUseCase _orderUseCase;
  OrderViewModel(this._orderUseCase);

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  void setOrders(List<OrderModel> orders) {
    _orders = orders;
    notifyListeners();
  }

  Future<void> loadOrders(String userId) async {
    try {
      final orders = await _orderUseCase.getAllOrders(userId);
      setOrders(orders ?? []);
    } catch (e) {
      print('Error loading orders: $e');
    }
  }

  Future<bool> createOrder(CreateOrderModel order) async {
    return await _orderUseCase.createOrder(order);
  }

  Future<void> fetchOrders(String userId) async {
    await _orderUseCase.getAllOrders(userId).then((orders) {
      setOrders(orders ?? []);
    });
  }

  Future<bool> upgradeOrderStatus(String orderId) async {
    try {
      return await _orderUseCase.upgradeOrderStatus(orderId);
    } catch (e) {
      print('Error upgrading order status: $e');
      return false;
    }
  }

  Future<TempUserModel> registerTempUser(TempUserModel user) async {
    try {
      return await _orderUseCase.registerTempUser(user);
    } catch (e) {
      throw Exception('Error registering temporary user: $e');
    }
  }

  Future<UserModel?> getTempUser(String userId) async {
    try {
      return await _orderUseCase.getTempUser(userId);
    } catch (e) {
      throw Exception('Error fetching temporary user: $e');
    }
  }

  Future<bool> updateTempUser(TempUserModel user) async {
    try {
      return await _orderUseCase.updateTempUser(user);
    } catch (e) {
      print('Error updating temporary user: $e');
      return false;
    }
  }

  // Guest lookup
  Future<OrderModel?> getOrderByIdForGuest({String? orderId, String? phone}) {
    return _orderUseCase.getOrderByIdForGuest(orderId: orderId, phone: phone);
  }
}
