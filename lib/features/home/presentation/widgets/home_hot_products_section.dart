import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';

class HomeHotProductsSection extends StatefulWidget {
  const HomeHotProductsSection({super.key});

  @override
  State<HomeHotProductsSection> createState() => _HomeHotProductsSectionState();
}

class _HomeHotProductsSectionState extends State<HomeHotProductsSection> {
  final List<Map<String, dynamic>> products = [
    {
      "img":
          "https://cdn.shopvnb.com/img/300x300/uploads/san_pham/vot-cau-long-lining-axforce-100_1741638904.webp",
      "name": "Vợt Cầu Lông Lining Axforce 100",
      "price": 5200000,
    },
    {
      "img":
          "https://cdn.shopvnb.com/img/300x300/uploads/san_pham/vot-cau-long-lining-calibar-900b_1740699662.jpg",
      "name": "Vợt cầu lông Lining Calibar 900B",
      "price": 4690000,
    },
    {
      "img":
          "https://cdn.shopvnb.com/img/300x300/uploads/san_pham/vot-cau-long-lining-axforce-80-do-rong-lua-chen-long-limited_1743108043.jpg",
      "name": "Vợt cầu lông Lining Axforce 80 Đỏ (Rồng Lửa) Chen Long Limited",
      "price": 9500000,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return Container(
            width: 120,
            margin: const EdgeInsets.only(right: 16),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(product["img"] as String),
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    text: product["name"]! as String,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black,
                      height: 1.2,
                    ),
                  ),
                ),
                Text(
                  convertValueToVND((product["price"]! as int).toDouble()),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
