import 'package:vnb_ban_hang/features/auth/data/models/temp_user.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:vnb_ban_hang/features/auth/data/services/auth.service.dart';
import 'package:vnb_ban_hang/features/order/data/models/create_order.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/data/services/order.service.dart';
import 'package:vnb_ban_hang/features/order/domain/repositories/order.repository.dart';

class OrderRepository implements IOrderRepository {
  final OrderService _orderService;
  final AuthService _authService;

  OrderRepository(this._orderService, this._authService);

  @override
  Future<bool> cancelOrder(String orderId) {
    throw UnimplementedError();
  }

  @override
  Future<bool> createOrder(CreateOrderModel order) {
    return _orderService.createOrder(order);
  }

  @override
  Future<OrderModel?> getOrderById(String orderId) {
    return _orderService.getOrderById(orderId);
  }

  @override
  Future<List<OrderModel>?> getOrders(String userId) {
    return _orderService.getOrders(userId);
  }

  @override
  Future<bool> upgradeOrderStatus(String orderId) {
    return _orderService.upgradeOrderStatus(orderId);
  }

  @override
  Future<UserModel?> getTempUser(String userId) {
    return _authService.getTempUser(userId);
  }

  @override
  Future<TempUserModel> registerTempUser(TempUserModel user) {
    return _authService.registerTempUser(user);
  }

  @override
  Future<bool> updateTempUser(TempUserModel user) {
    return _authService.updateTempUser(user);
  }

  @override
  Future<OrderModel?> getOrderByIdForGuest({String? orderId, String? phone}) {
    return _orderService.getOrderByIdForGuest(orderId: orderId, phone: phone);
  }
}
