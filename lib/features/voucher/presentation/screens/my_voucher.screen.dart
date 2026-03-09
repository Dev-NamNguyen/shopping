import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class MyVoucherScreen extends StatefulWidget {
  const MyVoucherScreen({super.key});

  @override
  State<MyVoucherScreen> createState() => _MyVoucherScreenState();
}

class _MyVoucherScreenState extends State<MyVoucherScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTab = 'all';

  final List<String> _tabs = [
    'Tất cả',
    'Có thể sử dụng',
    'Đã sử dụng',
    'Hết hạn',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedTab = _getTabFromIndex(_tabController.index);
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getTabFromIndex(int index) {
    switch (index) {
      case 0:
        return 'all';
      case 1:
        return 'available';
      case 2:
        return 'used';
      case 3:
        return 'expired';
      default:
        return 'all';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Voucher của tôi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.backgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: _showVoucherQR,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: colors.themeColor,
          labelColor: colors.themeColor,
          unselectedLabelColor: Colors.grey,
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) => _buildVoucherList()).toList(),
      ),
    );
  }

  Widget _buildVoucherList() {
    final vouchers = _getFilteredVouchers();

    if (vouchers.isEmpty) {
      return _buildEmptyVoucherList();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vouchers.length,
      itemBuilder: (context, index) {
        return _buildVoucherCard(vouchers[index]);
      },
    );
  }

  Widget _buildEmptyVoucherList() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_offer_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Không có voucher nào',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bạn chưa có voucher nào trong danh mục này',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVoucherCard(Map<String, dynamic> voucher) {
    final colors = context.resources.colors;
    final isExpired = voucher['status'] == 'expired';
    final isUsed = voucher['status'] == 'used';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Main content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Voucher icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isExpired || isUsed
                        ? Colors.grey[300]
                        : colors.themeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.local_offer,
                    color: isExpired || isUsed
                        ? Colors.grey[600]
                        : colors.themeColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),

                // Voucher details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        voucher['title'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isExpired || isUsed
                              ? Colors.grey[600]
                              : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        voucher['description'],
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Hết hạn: ${voucher['expiryDate']}',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Discount amount
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      voucher['discount'],
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: isExpired || isUsed
                            ? Colors.grey[600]
                            : colors.themeColor,
                      ),
                    ),
                    Text(
                      voucher['condition'],
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Status overlay
          if (isExpired || isUsed)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isExpired ? Colors.red : Colors.grey,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: Text(
                  isExpired ? 'HẾT HẠN' : 'ĐÃ SỬ DỤNG',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showVoucherQR() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('QR Code Voucher'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(Icons.qr_code, size: 150, color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Quét mã QR để sử dụng voucher',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  List<Map<String, dynamic>> _getFilteredVouchers() {
    final allVouchers = _getMockVouchers();

    switch (_selectedTab) {
      case 'available':
        return allVouchers.where((v) => v['status'] == 'available').toList();
      case 'used':
        return allVouchers.where((v) => v['status'] == 'used').toList();
      case 'expired':
        return allVouchers.where((v) => v['status'] == 'expired').toList();
      default:
        return allVouchers;
    }
  }

  List<Map<String, dynamic>> _getMockVouchers() {
    return [
      {
        'id': '1',
        'title': 'Giảm 10% cho đơn hàng từ 500K',
        'description': 'Áp dụng cho tất cả sản phẩm cầu lông',
        'discount': '-10%',
        'condition': 'Từ 500K',
        'expiryDate': '31/01/2024',
        'status': 'available',
      },
      {
        'id': '2',
        'title': 'Giảm 200K cho đơn hàng từ 1M',
        'description': 'Áp dụng cho vợt cầu lông cao cấp',
        'discount': '-200K',
        'condition': 'Từ 1M',
        'expiryDate': '15/02/2024',
        'status': 'available',
      },
      {
        'id': '3',
        'title': 'Giảm 50K cho đơn hàng từ 300K',
        'description': 'Áp dụng cho giày cầu lông',
        'discount': '-50K',
        'condition': 'Từ 300K',
        'expiryDate': '10/01/2024',
        'status': 'used',
      },
      {
        'id': '4',
        'title': 'Giảm 15% cho đơn hàng từ 800K',
        'description': 'Áp dụng cho tất cả sản phẩm',
        'discount': '-15%',
        'condition': 'Từ 800K',
        'expiryDate': '05/01/2024',
        'status': 'expired',
      },
      {
        'id': '5',
        'title': 'Miễn phí vận chuyển',
        'description': 'Áp dụng cho đơn hàng từ 200K',
        'discount': 'Freeship',
        'condition': 'Từ 200K',
        'expiryDate': '28/02/2024',
        'status': 'available',
      },
    ];
  }
}
