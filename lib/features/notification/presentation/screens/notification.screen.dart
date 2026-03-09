import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/dismiss_delete.action.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  int mainTab = 0;
  String productFilter = 'all';
  final orange = const Color(0xFFF26522);

  final notifications = [
    {
      'category': 'product',
      'sub': 'promo',
      'product': '',
      'title': 'Deal vợt giảm 50%',
      'description': 'Ưu đãi áp dụng toàn bộ vợt Yonex.',
      'time': DateTime.now().subtract(const Duration(hours: 2)),
      'read': false,
    },
    {
      'category': 'product',
      'sub': 'gift',
      'product': '',
      'title': 'Tặng voucher 100k cho bạn',
      'description': 'Áp dụng cho đơn hàng từ 500k.',
      'time': DateTime.now().subtract(const Duration(hours: 4)),
      'read': true,
    },
    {
      'category': 'product',
      'sub': 'discount',
      'product': '',
      'title': 'Giày Yonex giảm giá 30%',
      'description': 'Chỉ áp dụng cho mẫu giày cao cấp.',
      'time': DateTime.now().subtract(const Duration(days: 1, hours: 1)),
      'read': false,
    },
    {
      'category': 'other',
      'title': 'Hệ thống bảo trì lúc 23h',
      'description':
          'Dự kiến bảo trì 30 phút, vui lòng không đặt hàng trong thời gian này.',
      'time': DateTime.now().subtract(const Duration(days: 3)),
      'read': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = getFilteredList();

    Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var n in filtered) {
      String label = _dateLabel(n['time'] as DateTime);
      grouped.putIfAbsent(label, () => []).add(n);
    }

    return SafeArea(
      child: Column(
        children: [
          _buildMainTab(),
          if (mainTab == 0) _buildProductFilter(),
          const Divider(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: grouped.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                var entry = grouped.entries.elementAt(index);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: entry.value.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (ctx, i) {
                        final n = entry.value[i];
                        return NotificationItem(notification: n);
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> getFilteredList() {
    var filtered = notifications.where((n) {
      if (mainTab == 0 && n['category'] != 'product') return false;
      if (mainTab == 1 && n['category'] != 'other') return false;
      if (mainTab == 0 && productFilter != 'all' && n['sub'] != productFilter) {
        return false;
      }
      return true;
    }).toList();
    filtered.sort(
      (a, b) => (b['time'] as DateTime).compareTo(a['time'] as DateTime),
    );
    return filtered;
  }

  String _dateLabel(DateTime date) {
    DateTime now = DateTime.now();
    DateTime yesterday = now.subtract(const Duration(days: 1));

    if (date.day == now.day &&
        date.month == now.month &&
        date.year == now.year) {
      return 'Hôm nay';
    } else if (date.day == yesterday.day &&
        date.month == yesterday.month &&
        date.year == yesterday.year) {
      return 'Hôm qua';
    } else {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  Widget _buildMainTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _tabButton(
            'Sản phẩm',
            selected: mainTab == 0,
            onTap: () => setState(() => mainTab = 0),
          ),
          const SizedBox(width: 8),
          _tabButton(
            'Khác',
            selected: mainTab == 1,
            onTap: () => setState(() => mainTab = 1),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    const orange = Color(0xFFF26522);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF3ED) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: selected ? orange : Colors.grey.shade300),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? orange : Colors.black,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 8,
        children: [
          _filterChip('Tất cả', 'all'),
          _filterChip('Khuyến mãi', 'promo'),
          _filterChip('Giảm giá', 'discount'),
          _filterChip('Tặng quà', 'gift'),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: productFilter == value,
      selectedColor: const Color(0xFFFFF3ED),
      backgroundColor: Colors.grey.shade100,
      labelStyle: TextStyle(
        color:
            productFilter == value ? const Color(0xFFF26522) : Colors.black26,
      ),
      onSelected: (_) => setState(() => productFilter = value),
    );
  }
}

class NotificationItem extends StatefulWidget {
  final Map<String, dynamic> notification;
  const NotificationItem({super.key, required this.notification});

  @override
  State<NotificationItem> createState() => _NotificationItemState();
}

class _NotificationItemState extends State<NotificationItem>
    with TickerProviderStateMixin {
  final orange = const Color(0xFFF26522);
  late SlidableController slidableController;

  @override
  void initState() {
    super.initState();
    slidableController = SlidableController(this);
  }

  @override
  void dispose() {
    slidableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.notification;

    IconData icon = Icons.notifications;
    Color iconColor = Colors.grey.shade600;

    if (n['sub'] == 'promo') {
      icon = Icons.local_fire_department;
      iconColor = orange;
    } else if (n['sub'] == 'discount') {
      icon = Icons.sell;
      iconColor = orange;
    } else if (n['sub'] == 'gift') {
      icon = Icons.card_giftcard;
      iconColor = Colors.grey.shade600;
    } else if (n['category'] == 'other') {
      icon = Icons.settings;
      iconColor = Colors.grey.shade600;
    }

    return DismissDeleteAction(
      slidableController: slidableController,
      dismissCallback: () {
        // Viết logic xoá ở đây nếu cần
      },
      child: GestureDetector(
        onTap: () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            slidableController.openEndActionPane();
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: n['read'] == false
                  ? orange.withOpacity(0.7)
                  : Colors.grey.shade300,
              width: n['read'] == false ? 2 : 1,
            ),
          ),
          child: ListTile(
            leading: Icon(icon, color: iconColor),
            title: Text(
              n['title']!,
              style: TextStyle(
                fontWeight:
                    n['read'] == true ? FontWeight.normal : FontWeight.bold,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (n['description'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Text(
                      n['description']!,
                      style: const TextStyle(color: Colors.black87),
                    ),
                  ),
                Row(
                  children: [
                    Text(
                      DateFormat('HH:mm').format(n['time']),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    if (n['read'] == false)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(Icons.circle, size: 8, color: orange),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
