import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTab = 'all';

  final List<String> _tabs = ['Tất cả', 'Chưa đánh giá', 'Đã đánh giá'];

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
        return 'pending';
      case 2:
        return 'rated';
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
          'Đánh giá của tôi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colors.backgroundColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colors.themeColor,
          labelColor: colors.themeColor,
          unselectedLabelColor: Colors.grey,
          tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) => _buildRatingList()).toList(),
      ),
    );
  }

  Widget _buildRatingList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _getMockRatingItems().length,
      itemBuilder: (context, index) {
        final item = _getMockRatingItems()[index];
        return _buildRatingCard(item);
      },
    );
  }

  Widget _buildRatingCard(Map<String, dynamic> item) {
    final colors = context.resources.colors;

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
      child: Column(
        children: [
          // Product info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item['image'],
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image_not_supported),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['orderId'],
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mua ngày: ${item['purchaseDate']}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Rating section
          if (item['hasRated'])
            _buildExistingRating(item, colors)
          else
            _buildRatingForm(item, colors),

          // Action buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _viewProductDetail(item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Xem sản phẩm'),
                  ),
                ),
                const SizedBox(width: 12),
                if (!item['hasRated'])
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _submitRating(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.themeColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Gửi đánh giá',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExistingRating(Map<String, dynamic> item, dynamic colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.themeColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.themeColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Đánh giá của bạn:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colors.themeColor,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < item['rating'] ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 20,
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(item['comment'], style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            'Đánh giá ngày: ${item['ratingDate']}',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingForm(Map<String, dynamic> item, dynamic colors) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Đánh giá sản phẩm:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colors.themeColor,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    item['tempRating'] = index + 1;
                  });
                },
                child: Icon(
                  index < (item['tempRating'] ?? 0)
                      ? Icons.star
                      : Icons.star_border,
                  color: Colors.amber,
                  size: 30,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Viết đánh giá của bạn...',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                item['tempComment'] = value;
              });
            },
          ),
        ],
      ),
    );
  }

  void _viewProductDetail(Map<String, dynamic> item) {
    Navigator.pushNamed(
      context,
      '/product-detail',
      arguments: {'id': item['productId']},
    );
  }

  void _submitRating(Map<String, dynamic> item) {
    if (item['tempRating'] == null || item['tempRating'] == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn số sao đánh giá'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (item['tempComment'] == null || item['tempComment'].isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng viết đánh giá'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // TODO: Implement submit rating API call
    setState(() {
      item['hasRated'] = true;
      item['rating'] = item['tempRating'];
      item['comment'] = item['tempComment'];
      item['ratingDate'] = DateTime.now().toString().split(' ')[0];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đánh giá đã được gửi thành công'),
        backgroundColor: Colors.green,
      ),
    );
  }

  List<Map<String, dynamic>> _getMockRatingItems() {
    return [
      {
        'id': '1',
        'productId': 'prod1',
        'name': 'Vợt cầu lông Yonex Astrox 88D Pro',
        'orderId': 'Đơn hàng #VNB001',
        'purchaseDate': '15/01/2024',
        'image': 'https://via.placeholder.com/80',
        'hasRated': true,
        'rating': 5,
        'comment':
            'Sản phẩm chất lượng rất tốt, giao hàng nhanh chóng. Rất hài lòng!',
        'ratingDate': '20/01/2024',
      },
      {
        'id': '2',
        'productId': 'prod2',
        'name': 'Giày cầu lông Yonex Power Cushion 65 Z3',
        'orderId': 'Đơn hàng #VNB002',
        'purchaseDate': '12/01/2024',
        'image': 'https://via.placeholder.com/80',
        'hasRated': false,
        'tempRating': 0,
        'tempComment': '',
      },
      {
        'id': '3',
        'productId': 'prod3',
        'name': 'Áo cầu lông Yonex Men\'s Tournament',
        'orderId': 'Đơn hàng #VNB003',
        'purchaseDate': '10/01/2024',
        'image': 'https://via.placeholder.com/80',
        'hasRated': true,
        'rating': 4,
        'comment': 'Áo đẹp, chất liệu tốt. Giao hàng đúng hẹn.',
        'ratingDate': '18/01/2024',
      },
    ];
  }
}
