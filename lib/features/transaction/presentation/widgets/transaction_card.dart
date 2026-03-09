import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/show_dialog.utils.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart';

class TransactionCard extends StatefulWidget {
  final OrderModel order;
  const TransactionCard({super.key, required this.order});

  @override
  State<TransactionCard> createState() => _TransactionCardState();
}

class _TransactionCardState extends State<TransactionCard> {
  void _viewTransactionDetail(OrderModel order) {
    Navigator.pushNamed(
      context,
      RouteNames.orderDetail,
      arguments: {'order': order},
    );
  }

  String _formatDate(DateTime dt) {
    final d = dt.toLocal();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  void _cancelTransaction(OrderModel order) {
    showAlertDialog(
      context: context,
      title: 'Hủy giao dịch',
      content: 'Bạn có chắc chắn muốn hủy giao dịch #${order.id}?',
      onActionPressed: () => _confirmCancelTransaction(order),
    );
  }

  void _confirmCancelTransaction(OrderModel order) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã hủy giao dịch #${order.id}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final products = widget.order.transaction.orderProductItems;
    final totalItems = products.fold<int>(
      0,
      (sum, p) => sum + (p.quantity ?? 1),
    );

    Color statusColor;
    switch (widget.order.status) {
      case OrderStatus.pending:
        statusColor = Colors.orange;
        break;
      case OrderStatus.processing:
        statusColor = Colors.blue;
        break;
      case OrderStatus.shipping:
        statusColor = Colors.purple;
        break;
      case OrderStatus.delivered:
        statusColor = Colors.green;
        break;
      case OrderStatus.cancelled:
        statusColor = Colors.red;
        break;
      case OrderStatus.baokim:
      default:
        statusColor = colors.themeColor;
    }

    final borderRadius = BorderRadius.circular(14);
    return InkWell(
      onTap: () => _viewTransactionDetail(widget.order),
      borderRadius: borderRadius,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius,
          border: Border.all(color: Colors.grey.withOpacity(.12), width: .9),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: colors.themeColor.withOpacity(.06),
              blurRadius: 4,
              spreadRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            children: [
              // liquid background layer
              Positioned.fill(
                child: _LiquidBackground(
                  primary: statusColor,
                  accent: colors.themeColor,
                ),
              ),
              // content
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // thin top accent line
                  Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(.65),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Đơn hàng #${widget.order.id.substring(0, 8)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule,
                                    size: 13,
                                    color: Colors.grey[500],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatDate(widget.order.createdAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        _buildStatusChipDemo(
                          widget.order.status?.name ?? 'unknown',
                          widget.order.id,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  // PRODUCTS LIST (compact)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(
                      children: [
                        for (int i = 0; i < products.length && i < 3; i++) ...[
                          _ProductMiniTile(item: products[i]),
                          if (i < products.length - 1 && i < 2)
                            const SizedBox(height: 6),
                        ],
                        if (products.length > 3) ...[
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '+${products.length - 3} sản phẩm khác',
                              style: TextStyle(
                                fontSize: 11,
                                color: colors.themeColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  // SUMMARY + ACTIONS inline to save space
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                convertValueToVND(
                                  widget.order.transaction.total,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: colors.themeColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$totalItems sp · ${widget.order.transaction.paymentType.value}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.order.status == OrderStatus.pending)
                          _SmallTextButton(
                            label: 'Hủy',
                            color: Colors.red,
                            onTap: () => _cancelTransaction(widget.order),
                          ),
                        if (widget.order.status == OrderStatus.pending)
                          const SizedBox(width: 8),
                        _SmallTextButton(
                          label: 'Chi tiết',
                          color: colors.themeColor,
                          onTap: () => _viewTransactionDetail(widget.order),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChipDemo(String status, String orderId) {
    Color chipColor;
    String statusText;

    switch (status) {
      case 'pending':
        chipColor = Colors.orange;
        statusText = 'Chờ xác nhận';
        break;
      case 'processing':
        chipColor = Colors.blue;
        statusText = 'Chờ lấy hàng';
        break;
      case 'shipping':
        chipColor = Colors.purple;
        statusText = 'Chờ giao hàng';
        break;
      case 'delivered':
        chipColor = Colors.green;
        statusText = 'Đã giao';
        break;
      case 'cancelled':
        chipColor = Colors.red;
        statusText = 'Đã hủy';
        break;
      default:
        chipColor = Colors.grey;
        statusText = 'Không xác định';
    }

    return GestureDetector(
      onTap: () async {
        showAlertDialog(
          context: context,
          title: "Cập nhật trạng thái",
          content:
              "Bạn có chắc chắn muốn cập nhật trạng thái đơn hàng này không?",
          onActionPressed: () async {
            // Call the method to update order status
            // final result = await _orderViewModel.upgradeOrderStatus(orderId);
            // if (result) {
            //   // Optionally, refresh the orders list after upgrading status
            //   await _orderViewModel
            //       .loadOrders(_orderViewModel.orders.first.userId);
            // }
            // namnguyenn.devv
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: chipColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: chipColor.withOpacity(0.3)),
        ),
        child: Text(
          statusText,
          style: TextStyle(
            color: chipColor,
            fontSize: 8,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _LiquidBackground extends StatelessWidget {
  final Color primary;
  final Color accent;
  const _LiquidBackground({required this.primary, required this.accent});
  @override
  Widget build(BuildContext context) {
    // Organic circles with blur & radial gradients.
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          children: [
            // base subtle tint
            Container(color: Colors.white),
            Positioned(
              top: -h * .15,
              left: -w * .25,
              child: _bubble(primary.withOpacity(.18), w * .6),
            ),
            Positioned(
              top: h * .25,
              right: -w * .2,
              child: _bubble(accent.withOpacity(.10), w * .5),
            ),
            Positioned(
              bottom: -h * .2,
              left: w * .15,
              child: _bubble(primary.withOpacity(.12), w * .55),
            ),
            // soft gradient overlay to keep readability
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(.85),
                      Colors.white.withOpacity(.90),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _bubble(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
      ),
    );
  }
}

class _SmallTextButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _SmallTextButton({
    required this.label,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _ProductMiniTile extends StatelessWidget {
  final OrderProductItem item;
  const _ProductMiniTile({required this.item});
  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.network(
              item.imageUrl ?? 'https://via.placeholder.com/56',
              width: 44,
              height: 44,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 44,
                height: 44,
                color: Colors.grey.shade300,
                child: const Icon(Icons.image_not_supported, size: 16),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name ?? 'Sản phẩm',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  convertValueToVND((item.price ?? 0).toInt()),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.themeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
