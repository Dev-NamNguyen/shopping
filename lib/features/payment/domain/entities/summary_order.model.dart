import 'package:vnb_ban_hang/features/payment/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';

class SummaryOrderEntity {
  final List<OrderModel> orders;
  TotalCart totalCart;
  final String? note;

  SummaryOrderEntity({
    required this.orders,
    required this.totalCart,
    this.note,
  });
}
