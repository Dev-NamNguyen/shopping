import 'package:vnb_ban_hang/features/auth/data/models/temp_user.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/create_order.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';

abstract class IOrderRepository {
  Future<bool> createOrder(CreateOrderModel order);
  Future<List<OrderModel>?> getOrders(String userId);
  Future<bool> upgradeOrderStatus(String orderId);
  Future<OrderModel?> getOrderById(String orderId);
  Future<bool> cancelOrder(String orderId);
  Future<TempUserModel> registerTempUser(TempUserModel user);
  Future<UserModel?> getTempUser(String userId);
  Future<bool> updateTempUser(TempUserModel user);

  // Guest order lookup (no auth required)
  Future<OrderModel?> getOrderByIdForGuest({String? orderId, String? phone});
}
