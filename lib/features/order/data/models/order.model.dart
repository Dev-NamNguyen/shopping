import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart';

class OrderModel {
  final String id;
  final String userId;
  final String address;
  final String orderUsername;
  final String orderUserPhone;
  final OrderStatus? status;
  final TransactionModel transaction;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.address,
    required this.orderUsername,
    required this.orderUserPhone,
    this.status,
    required this.transaction,
    required this.createdAt,
    required this.updatedAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    print("🚀 ~ OrderModel.fromJson: $json");
    return OrderModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      address: json['address'] ?? '',
      orderUsername: json['orderUsername'] ?? '',
      orderUserPhone: json['orderUserPhone'] ?? '',
      status: OrderStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => OrderStatus.pending,
      ),
      transaction: TransactionModel.fromJson(json['transaction']),
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  @override
  String toString() {
    return 'OrderModel(id: $id, address: $address, orderUsername: $orderUsername, orderUserPhone: $orderUserPhone, status: $status, transaction: ${transaction.toString()}, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

class TransactionModel {
  final List<OrderProductItem> orderProductItems;
  final double total;
  final PaymentType paymentType;
  final String note;

  TransactionModel({
    required this.orderProductItems,
    required this.total,
    required this.paymentType,
    required this.note,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      orderProductItems: (json['orderProductItems'] as List)
          .map((item) => OrderProductItem.fromJson(item))
          .toList(),
      total: (json['total'] as int).toDouble(),
      paymentType: PaymentType.values.firstWhere(
        (e) => e.value == json['paymentMethod'],
        orElse: () => PaymentType.cod,
      ),
      note: json['note'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderProductItems':
          orderProductItems.map((item) => item.toJson()).toList(),
      'total': total,
      'paymentType': paymentType.name,
      'note': note,
    };
  }

  @override
  String toString() {
    return 'TransactionModel(total: $total, paymentType: $paymentType, note: $note)';
  }
}

class OrderProductItem {
  final String? id;
  final String? name;
  final double? price;
  final int? quantity;
  final int? discount;
  final String? imageUrl;
  final String? idProduct;

  OrderProductItem({
    this.id,
    this.name,
    this.price,
    this.discount,
    this.imageUrl,
    this.idProduct,
    this.quantity,
  });

  factory OrderProductItem.fromJson(Map<String, dynamic> json) {
    return OrderProductItem(
      id: json['id'] as String?,
      name: json['name'] as String?,
      price: json['price'] is int
          ? (json['price'] as int).toDouble()
          : (json['price'] is String ? double.tryParse(json['price']) : null),
      discount: json['discount'] is int
          ? json['discount'] as int
          : (json['discount'] is String
              ? int.tryParse(json['discount'])
              : null),
      quantity: json['quantity'] as int?,
      imageUrl: json['image'] as String?,
      idProduct: (json['idProduct'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'discount': discount,
      'quantity': quantity,
      'image': imageUrl,
      'idProduct': idProduct,
    };
  }
}

enum PaymentType {
  cod("Thann toán khi nhận hàng"),
  bankTransfer("Chuyển khoản ngân hàng"),
  momo("Thanh toán qua Momo"),
  zalopay("Thanh toán qua ZaloPay"),
  baokim("Trả qua Bảo Kim");

  final String value;
  const PaymentType(this.value);
}
