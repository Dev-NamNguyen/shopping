import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';

class MainDrawer extends StatefulWidget {
  const MainDrawer({super.key});

  @override
  State<MainDrawer> createState() => _MainDrawerState();
}

class _MainDrawerState extends State<MainDrawer> {
  final Map<String, bool> _expanded = {};

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.85,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colors.themeColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/white_logo.png',
                  width: 100,
                  height: 100,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Danh Mục Sản Phẩm',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18.0,
                  ),
                ),
              ],
            ),
          ),
          _buildItem(title: 'TRANG CHỦ'),
          _buildExpandable(
            title: 'SẢN PHẨM',
            subItems: [
              'Vợt Cầu Lông',
              'Giày Cầu Lông',
              'Áo Cầu Lông',
              'Váy cầu lông',
              'Quần Cầu Lông',
              'Túi Vợt Cầu Lông',
              'Balo Cầu Lông',
              'Phụ Kiện Cầu Lông',
              'Vợt PickleBall',
              'Giày Pickleball',
              'Túi Pickleball',
              'Áo Pickleball',
              'Quần Pickleball',
              'Bóng Pickleball',
              'Váy Pickleball',
            ],
          ),
          _buildItem(title: 'SALE OFF'),
          _buildItem(title: 'TIN TỨC'),
          _buildItem(title: 'CHÍNH SÁCH NHƯỢNG QUYỀN'),
          _buildItem(title: 'HƯỚNG DẪN'),
          _buildItem(title: 'CÔNG NGHỆ SẢN PHẨM'),
          _buildItem(title: 'GIỚI THIỆU'),
          _buildItem(title: 'LIÊN HỆ'),
        ],
      ),
    );
  }

  Widget _buildItem({required String title}) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: () {
        // Xử lý khi nhấn vào
      },
    );
  }

  Widget _buildExpandable({
    required String title,
    required List<String> subItems,
  }) {
    final isOpen = _expanded[title] ?? false;
    return ExpansionTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.orange,
          fontWeight: FontWeight.bold,
        ),
      ),
      initiallyExpanded: isOpen,
      children: subItems.map((sub) {
        return ListTile(
          title: Text(sub),
          trailing: const Icon(Icons.add, size: 18),
          onTap: () {
            // Xử lý khi nhấn vào từng mục con
          },
        );
      }).toList(),
      onExpansionChanged: (expanded) {
        setState(() {
          _expanded[title] = expanded;
        });
      },
    );
  }
}
