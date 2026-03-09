import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: const Text('Lịch sử đơn hàng'),
        backgroundColor: colors.backgroundColor,
        elevation: 0,
      ),
      body: const Center(child: Text('Order History Screen - Coming Soon')),
    );
  }
}
