import 'package:flutter/material.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/services/session_manager.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order.viewmodel.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart';
import 'package:provider/provider.dart';

class OrderPlanWidget extends StatefulWidget {
  const OrderPlanWidget({super.key});

  @override
  State<OrderPlanWidget> createState() => _OrderPlanWidgetState();
}

class _OrderPlanWidgetState extends State<OrderPlanWidget> {
  late OrderViewModel _orderViewModel;

  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _orderViewModel.fetchOrders(
        SessionManager.instance.currentUser!.uid,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    _orderViewModel = context.watch<OrderViewModel>();

    final Map<String, int> orderPlanCount = {
      "pending": _orderViewModel.orders
          .where((order) => order.status == OrderStatus.pending)
          .length,
      "processing": _orderViewModel.orders
          .where((order) => order.status == OrderStatus.processing)
          .length,
      "shipping": _orderViewModel.orders
          .where((order) => order.status == OrderStatus.shipping)
          .length,
      "delivered": _orderViewModel.orders
          .where((order) => order.status == OrderStatus.delivered)
          .length,
    };

    final List<IconTitleModel> iconTitles = [
      IconTitleModel(
        icon: Badge.count(
          count: orderPlanCount['pending'] ?? 0,
          isLabelVisible: orderPlanCount['pending'] != null &&
              orderPlanCount['pending']! > 0,
          child: const Icon(LineAwesomeIcons.wallet_solid),
        ),
        title: 'Chờ xác nhận',
        textSize: 8,
        onTap: () => {
          Navigator.pushNamed(
            context,
            RouteNames.transactionHistory,
            arguments: {'tab': OrderStatus.pending.value},
          ),
        },
      ),
      IconTitleModel(
        icon: Badge.count(
          count: orderPlanCount['processing'] ?? 0,
          isLabelVisible: orderPlanCount['processing'] != null &&
              orderPlanCount['processing']! > 0,
          child: const Icon(LineAwesomeIcons.box_open_solid),
        ),
        title: 'Chờ lấy hàng',
        textSize: 8,
        onTap: () => {
          Navigator.pushNamed(
            context,
            RouteNames.transactionHistory,
            arguments: {'tab': OrderStatus.processing.value},
          ),
        },
      ),
      IconTitleModel(
        icon: Badge.count(
          count: orderPlanCount['shipping'] ?? 0,
          isLabelVisible: orderPlanCount['shipping'] != null &&
              orderPlanCount['shipping']! > 0,
          child: const Icon(LineAwesomeIcons.truck_solid),
        ),
        title: 'Chờ giao hàng',
        textSize: 8,
        onTap: () => {
          Navigator.pushNamed(
            context,
            RouteNames.transactionHistory,
            arguments: {'tab': OrderStatus.shipping.value},
          ),
        },
      ),
      IconTitleModel(
        icon: Badge.count(
          count: orderPlanCount['delivered'] ?? 0,
          isLabelVisible: orderPlanCount['delivered'] != null &&
              orderPlanCount['delivered']! > 0,
          child: const Icon(LineAwesomeIcons.splotch_solid),
        ),
        title: 'Đánh giá',
        textSize: 8,
        onTap: () => {
          Navigator.pushNamed(
            context,
            RouteNames.transactionHistory,
            arguments: {'tab': OrderStatus.delivered.value},
          ),
        },
      ),
    ];

    return Container(
      height: 70,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 4)),
        ],
        color: Colors.white,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: buildItemsWithSeparators(iconTitles),
      ),
    );
  }

  List<Widget> buildItemsWithSeparators(List<IconTitleModel> iconTitles) {
    List<Widget> children = [];

    for (int i = 0; i < iconTitles.length; i++) {
      children.add(IconTitle(iconTitleModel: iconTitles[i]));

      if (i != iconTitles.length - 1) {
        children.add(
          Container(
            height: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: const VerticalDivider(
              width: 20, // khoảng cách giữa item và separator
              thickness: 1,
              color: Colors.grey,
            ),
          ),
        );
      }
    }

    return children;
  }

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 24, color: Colors.black54),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IconTitleModel {
  final Widget icon;
  final String title;
  final double? textSize;
  final Color? textColor;
  final Function()? onTap;

  IconTitleModel({
    required this.icon,
    required this.title,
    this.textSize,
    this.textColor,
    this.onTap,
  });
}

class IconTitle extends StatelessWidget {
  final IconTitleModel iconTitleModel;

  const IconTitle({super.key, required this.iconTitleModel});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: iconTitleModel.onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          iconTitleModel.icon,
          const SizedBox(height: 5),
          Text(
            iconTitleModel.title,
            style: TextStyle(
              color: iconTitleModel.textColor ?? Colors.black,
              fontSize: iconTitleModel.textSize ?? 12,
            ),
          ),
        ],
      ),
    );
  }
}
