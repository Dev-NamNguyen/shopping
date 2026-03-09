import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/core/widgets/molecules/text_divider.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/product_grid.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/widgets/transaction_card.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TransactionViewModel _transactionViewModel;
  late OrderViewModel _orderViewModel;

  final List<String> _statusTabs =
      OrderStatus.values.map((e) => e.value).toList();
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _statusTabs.length, vsync: this);
    _tabController.addListener(() {
      // setState(() {
      //   _selectedStatus = _getStatusFromIndex(_tabController.index);
      // });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _transactionViewModel = Provider.of<TransactionViewModel>(
        context,
        listen: false,
      );
      if (_transactionViewModel.currentTab.isNotEmpty &&
          _statusTabs.contains(_transactionViewModel.currentTab)) {
        final idx = _statusTabs.indexOf(_transactionViewModel.currentTab);
        if (idx >= 0 && idx < _tabController.length) {
          setState(() {
            _tabController.index = idx;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final size = MediaQuery.of(context).size;
    _orderViewModel = context.watch<OrderViewModel>();

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Đơn đã mua',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.backgroundColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          dividerHeight: 0.5,
          dividerColor: Colors.black.withOpacity(0.1),
          indicatorColor: colors.themeColor,
          labelColor: colors.themeColor,
          tabAlignment: TabAlignment.start,
          unselectedLabelColor: Colors.grey,
          tabs: _statusTabs.map((status) => Tab(text: status)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _statusTabs.map((status) {
          return SizedBox(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  _buildTransactionList(status),
                  SizedBox(height: size.height * 0.1),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size.width * 0.15,
                    ),
                    child: const TextDivider(
                      text: Text(
                        "Có thể bạn cũng thích",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  const ProductGrid(),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTransactionList(String status) {
    // final transactions = _getMockTransactions().where((tr) {
    //   return tr['status'] ==
    //       OrderStatus.values
    //           .firstWhere(
    //             (tab) => tab.value == status,
    //             orElse: () => OrderStatus.baokim,
    //           )
    //           .name; // Show all transactions if status is 'other'
    // }).toList();
    final orders = _orderViewModel.orders.where((order) {
      return order.status?.value == status;
    }).toList();
    return Builder(
      builder: (context) {
        final size = MediaQuery.of(context).size;
        return Container(
          color: Colors.white,
          child: orders.isNotEmpty
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    ...orders.map((order) {
                      return KeyedSubtree(
                        key: Key('order-${order.id}'),
                        child: TransactionCard(order: order),
                      );
                    }),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: size.height * 0.3,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/icons/empty_list_order.png',
                            width: 70,
                            height: 70,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Bạn chưa có đơn hàng nào cả',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildTransactionItem(OrderProductItem item) {
    return Builder(
      builder: (context) {
        final colors = context.resources.colors;
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name ?? 'Không rõ tên sản phẩm',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Số lượng: ${item.quantity}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.price != null
                        ? convertValueToVND(item.price!)
                        : 'Giá không xác định',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colors.themeColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(4),
              margin: const EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.imageUrl ?? 'https://via.placeholder.com/60',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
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

    return Container(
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
    );
  }

  List<Map<String, dynamic>> _getMockTransactions() {
    return [
      {
        'id': 'TXN001',
        'date': '15/01/2024',
        'status': 'delivered',
        'total': '2.500.000đ',
        'items': [
          {
            'name': 'Vợt cầu lông Yonex Astrox 88D Pro',
            'price': '1.800.000đ',
            'quantity': 1,
            'image':
                'https://cdn.shopvnb.com/uploads/gallery/giay-cau-long-yonex-88-dial-3-2025-light-begie-chinh-hang_1754100762.webp',
          },
          {
            'name': 'Giày cầu lông Yonex Power Cushion 65 Z3',
            'price': '700.000đ',
            'quantity': 1,
            'image':
                'https://cdn.shopvnb.com/uploads/gallery/giay-cau-long-yonex-88-dial-3-2025-light-begie-chinh-hang_1754100762.webp',
          },
        ],
      },
      {
        'id': 'TXN002',
        'date': '12/01/2024',
        'status': 'shipping',
        'total': '1.200.000đ',
        'items': [
          {
            'name': 'Áo cầu lông Yonex Men\'s Tournament',
            'price': '450.000đ',
            'quantity': 2,
            'image':
                'https://cdn.shopvnb.com/uploads/gallery/giay-cau-long-yonex-88-dial-3-2025-light-begie-chinh-hang_1754100762.webp',
          },
          {
            'name': 'Quần cầu lông Yonex Men\'s Tournament',
            'price': '300.000đ',
            'quantity': 1,
            'image':
                'https://cdn.shopvnb.com/uploads/gallery/giay-cau-long-yonex-88-dial-3-2025-light-begie-chinh-hang_1754100762.webp',
          },
        ],
      },
      {
        'id': 'TXN003',
        'date': '10/01/2024',
        'status': 'pending',
        'total': '3.500.000đ',
        'items': [
          {
            'name': 'Vợt cầu lông Victor Auraspeed 90K',
            'price': '2.200.000đ',
            'quantity': 1,
            'image':
                'https://cdn.shopvnb.com/uploads/gallery/giay-cau-long-yonex-88-dial-3-2025-light-begie-chinh-hang_1754100762.webp',
          },
          {
            'name': 'Bộ bóng cầu lông Victor Master Ace',
            'price': '1.300.000đ',
            'quantity': 1,
            'image':
                'https://cdn.shopvnb.com/uploads/gallery/giay-cau-long-yonex-88-dial-3-2025-light-begie-chinh-hang_1754100762.webp',
          },
        ],
      },
    ];
  }
}
