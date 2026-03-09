import 'package:vnb_ban_hang/features/auth/data/models/temp_user.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/create_order.model.dart';
import 'package:vnb_ban_hang/features/order/domain/entities/order.entity.dart';
import 'package:vnb_ban_hang/features/order/domain/repositories/order.repository.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';

class OrderUseCase {
  final IOrderRepository _orderRepository;

  OrderUseCase(this._orderRepository);

  Future<bool> createOrder(CreateOrderModel order) async {
    return await _orderRepository.createOrder(order);
  }

  Future<OrderEntity> getOrderById(String orderId) async {
    final order = await _orderRepository.getOrderById(orderId);
    return OrderEntity(order: order);
  }

  Future<List<OrderModel>?> getAllOrders(String userId) async {
    final orders = await _orderRepository.getOrders(userId);
    return orders;
  }

  Future<bool> upgradeOrderStatus(String orderId) async {
    return await _orderRepository.upgradeOrderStatus(orderId);
  }

  Future<TempUserModel> registerTempUser(TempUserModel user) async {
    return await _orderRepository.registerTempUser(user);
  }

  Future<UserModel?> getTempUser(String userId) async {
    return await _orderRepository.getTempUser(userId);
  }

  Future<bool> updateTempUser(TempUserModel user) async {
    return await _orderRepository.updateTempUser(user);
  }

  // Guest order lookup
  Future<OrderModel?> getOrderByIdForGuest({String? orderId, String? phone}) {
    return _orderRepository.getOrderByIdForGuest(
      orderId: orderId,
      phone: phone,
    );
  }
}
