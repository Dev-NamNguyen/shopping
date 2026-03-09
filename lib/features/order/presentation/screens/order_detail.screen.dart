import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/order_rating.model.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order.viewmodel.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order_rating.viewmodel.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart'; // Added for OrderStatus

class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel get order => widget.order;

  Color _statusColor(OrderStatus status, BuildContext context) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.processing:
        return Colors.amber; // Fallback if custom warning not defined
      case OrderStatus.shipping:
        return Colors.blue;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
      case OrderStatus.baokim:
        return Colors.purple;
    }
  }

  String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Chờ xác nhận';
      case OrderStatus.processing:
        return 'Đang xử lý';
      case OrderStatus.shipping:
        return 'Đang giao';
      case OrderStatus.delivered:
        return 'Đã giao';
      case OrderStatus.cancelled:
        return 'Đã hủy';
      case OrderStatus.baokim:
        return 'Bảo Kim';
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderRatingViewModel>().loadOrderRatings(order.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ratingVm = context.watch<OrderRatingViewModel>();
    final overall = ratingVm.overallFor(order.id);
    final transaction = order.transaction;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết đơn hàng'),
        actions: [
          if (order.status == OrderStatus.pending)
            TextButton(
              onPressed: () {}, // future: cancel action
              child: const Text('Hủy', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            title: 'Trạng thái',
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(
                      order.status ?? OrderStatus.pending,
                      context,
                    ).withOpacity(.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: _statusColor(
                          order.status ?? OrderStatus.pending,
                          context,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _statusLabel(order.status ?? OrderStatus.pending),
                        style: TextStyle(
                          color: _statusColor(
                            order.status ?? OrderStatus.pending,
                            context,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '#${order.id.substring(0, 8)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          // --- NEW: Overall order rating section (only when delivered) ---
          if (order.status == OrderStatus.delivered)
            _buildSection(
              title: 'Đánh giá đơn hàng',
              child: ratingVm.loading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : overall == null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bạn hài lòng với trải nghiệm mua hàng tổng thể chứ?',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.black54),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () => _showOrderRatingSheet(context),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(
                                Icons.star_border_rounded,
                                color: Colors.amber,
                              ),
                              label: const Text('Đánh giá ngay'),
                            ),
                            // if (ratingVm.error != null) ...[
                            //   const SizedBox(height: 8),
                            //   Text(ratingVm.error!,
                            //       style: const TextStyle(
                            //           color: Colors.red, fontSize: 12)),
                            // ]
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ...List.generate(
                                  5,
                                  (i) => Icon(
                                    i < overall.stars
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    size: 22,
                                    color: Colors.amber,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${overall.stars}/5',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () => _showOrderRatingSheet(
                                    context,
                                    initial: overall,
                                  ),
                                  child: const Text('Chỉnh sửa'),
                                ),
                              ],
                            ),
                            if (overall.comment.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                overall.comment,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ],
                        ),
            ),
          _buildSection(
            title: 'Sản phẩm',
            child: Column(
              children: [
                for (final item in transaction.orderProductItems)
                  _buildProductItem(context, item),
              ],
            ),
          ),
          _buildSection(
            title: 'Thanh toán',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRow('Phương thức', transaction.paymentType.value),
                _buildRow(
                  'Tổng tiền',
                  convertValueToVND(transaction.total.toInt()),
                ),
                if (transaction.note.isNotEmpty)
                  _buildRow('Ghi chú', transaction.note),
              ],
            ),
          ),
          // _buildSection(
          //   title: 'Địa chỉ giao hàng',
          //   child: Text(transaction.address),
          // ),
          const SizedBox(height: 24),
          if (order.status == OrderStatus.pending)
            ElevatedButton.icon(
              onPressed: () async {
                final vm = context.read<OrderViewModel>();
                final ok = await vm.upgradeOrderStatus(order.id);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok ? 'Đã cập nhật trạng thái' : 'Cập nhật thất bại',
                    ),
                  ),
                );
                if (ok) {
                  Navigator.pop(context, true);
                }
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Xác nhận đơn'),
            ),
        ],
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, OrderProductItem item) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          RouteNames.productDetail,
          arguments: {'id': item.idProduct},
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade200,
                ),
                child: const Icon(Icons.image_not_supported_outlined, size: 28),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? 'Sản phẩm',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        convertValueToVND((item.price ?? 0).toInt()),
                        style: TextStyle(
                          color: context.resources.colors.themeColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if ((item.discount ?? 0) > 0)
                        Text(
                          '-${item.discount}%',
                          style: TextStyle(
                            color: context.resources.colors.themeColor,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SL: ${item.quantity ?? 1}',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  if (order.status == OrderStatus.delivered)
                    Row(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              backgroundColor: context
                                  .resources.colors.themeColor
                                  .withOpacity(.08),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              _showRatingSheet(context, item);
                            },
                            icon: Icon(
                              Icons.star,
                              size: 18,
                              color: context.resources.colors.themeColor,
                            ),
                            label: Text(
                              'Đánh giá',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: context.resources.colors.themeColor,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              RouteNames.productDetail,
                              arguments: {'id': item.idProduct},
                            );
                          },
                          child: Text(
                            "Mua lại",
                            style: TextStyle(
                              color: context.resources.colors.itemColor2,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRatingSheet(BuildContext context, OrderProductItem item) {
    final themeColor = context.resources.colors.themeColor;
    double rating = 5;
    final TextEditingController commentCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.15),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: StatefulBuilder(
                builder: (ctx, setState) => Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Đánh giá sản phẩm',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.name ?? 'Sản phẩm',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(ctx),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                        children: [
                          Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(5, (index) {
                                final filled = rating >= index + 1;
                                return GestureDetector(
                                  onTap: () => setState(
                                    () => rating = (index + 1).toDouble(),
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      filled
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      size: 40,
                                      color: filled
                                          ? Colors.amber
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.lightbulb, color: Colors.amber[700]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _hintForRating(rating.toInt()),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: commentCtrl,
                            maxLines: 5,
                            textInputAction: TextInputAction.newline,
                            decoration: InputDecoration(
                              labelText: 'Chia sẻ trải nghiệm của bạn',
                              alignLabelWithHint: true,
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              contentPadding: const EdgeInsets.all(14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: themeColor,
                                  width: 1.4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    side: BorderSide(
                                      color: Colors.grey.shade300,
                                      width: 1,
                                    ),
                                  ),
                                  child: const Text('Đóng'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Đã gửi ${rating.toInt()}/5 cho sản phẩm',
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: themeColor,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Gửi đánh giá',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // --- NEW: bottom sheet for overall order rating ---
  void _showOrderRatingSheet(
    BuildContext context, {
    OrderRatingModel? initial,
  }) {
    final ratingVm = context.read<OrderRatingViewModel>();
    final themeColor = context.resources.colors.themeColor;
    double rating = (initial?.stars ?? 5).toDouble();
    final TextEditingController commentCtrl = TextEditingController(
      text: initial?.comment ?? '',
    );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.15),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: StatefulBuilder(
                builder: (ctx, setState) {
                  return Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 48,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Đánh giá đơn hàng',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(ctx),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                          children: [
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(5, (index) {
                                  final filled = rating >= index + 1;
                                  return GestureDetector(
                                    onTap: () => setState(
                                      () => rating = (index + 1).toDouble(),
                                    ),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(
                                        filled
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        size: 40,
                                        color: filled
                                            ? Colors.amber
                                            : Colors.grey.shade400,
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb,
                                    color: Colors.amber[700],
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _hintForOrderRating(rating.toInt()),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: commentCtrl,
                              maxLines: 4,
                              decoration: InputDecoration(
                                labelText:
                                    'Chia sẻ trải nghiệm tổng thể (dịch vụ, tốc độ, đóng gói...)',
                                alignLabelWithHint: true,
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                contentPadding: const EdgeInsets.all(14),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide(
                                    color: themeColor,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      side: BorderSide(
                                        color: Colors.grey.shade300,
                                        width: 1,
                                      ),
                                    ),
                                    child: const Text('Đóng'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      final stars = rating.toInt();
                                      // final comment = commentCtrl.text.trim();
                                      // await ratingVm.submitOverall(
                                      //   orderId: order.id,
                                      //   stars: stars,
                                      //   comment: comment,
                                      //   userId:
                                      //       'currentUser', // TODO: inject real user id
                                      // );
                                      if (!mounted) return;
                                      Navigator.pop(ctx);
                                      if (ratingVm.error == null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Đã gửi đánh giá đơn hàng $stars/5',
                                            ),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Lỗi: ${ratingVm.error}',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: themeColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      initial == null
                                          ? 'Gửi đánh giá'
                                          : 'Cập nhật',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    ).whenComplete(() {});
  }

  String _hintForOrderRating(int stars) {
    switch (stars) {
      case 5:
        return 'Xuất sắc! Mọi thứ đều hoàn hảo? Hãy chia sẻ điểm khiến bạn ấn tượng.';
      case 4:
        return 'Rất tốt! Có điểm nhỏ nào cần cải thiện không?';
      case 3:
        return 'Tạm ổn. Điều gì làm trải nghiệm chưa vượt mong đợi?';
      case 2:
        return 'Chưa hài lòng. Vấn đề chính bạn gặp phải là gì?';
      case 1:
        return 'Rất tệ. Hãy mô tả chi tiết để chúng tôi cải thiện.';
      default:
        return '';
    }
  }

  String _hintForRating(int stars) {
    // product rating hint (restored)
    switch (stars) {
      case 5:
        return 'Tuyệt vời! Bạn hãy chia sẻ điều bạn thích nhất về sản phẩm.';
      case 4:
        return 'Rất tốt! Sản phẩm có điểm nào có thể cải thiện?';
      case 3:
        return 'Ổn. Điều gì làm bạn chưa hoàn toàn hài lòng?';
      case 2:
        return 'Chưa tốt. Mô tả vấn đề bạn gặp phải giúp chúng tôi cải thiện.';
      case 1:
        return 'Rất tệ. Hãy nói rõ vấn đề lớn nhất bạn gặp phải.';
      default:
        return '';
    }
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: .3,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
