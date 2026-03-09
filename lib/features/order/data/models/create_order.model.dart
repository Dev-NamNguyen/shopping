import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';

class CreateOrderModel {
  final String address;
  final String orderUsername;
  final String orderUserPhone;
  final String userId; // Assuming userId is not needed for CreateOrderModel
  final TransactionModel? transaction;

  CreateOrderModel({
    required this.userId,
    required this.address,
    required this.orderUsername,
    required this.orderUserPhone,
    required this.transaction,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'address': address,
      'orderUsername': orderUsername,
      'orderUserPhone': orderUserPhone,
      'transaction': transaction?.toJson(),
    };
  }
}
