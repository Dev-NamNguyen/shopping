import 'package:flutter/material.dart';

class HomeNewsSection extends StatefulWidget {
  const HomeNewsSection({super.key});

  @override
  State<HomeNewsSection> createState() => _HomeNewsSectionState();
}

class _HomeNewsSectionState extends State<HomeNewsSection> {
  final List<Map<String, dynamic>> newsList = [
    {
      "img":
          "https://cdn.shopvnb.com/img/600x360/uploads/tin_tuc/vnb-tan-binh-cn2_1744144207.webp",
      "title":
          "Hân Hoan Khai Trương Cửa Hàng Thể Thao VNB Thanh Trì Với Vô Vàn Khuyến Mãi Đang Chờ Đón Các...",
      "date": "09-06-2025 16:46",
      "id": 1,
    },
    {
      "img":
          "https://cdn.shopvnb.com/img/600x360/uploads/tin_tuc/vnb-tan-binh-cn2_1744144207.webp",
      "title":
          "Khám Phá Sân Cầu Lông Nguyễn Trọng Quyền Uy Tín Và Chất Lượng Đáng Để Trải Nghiệm Nhất Tại Quận...",
      "date": "18-06-2025 14:43",
      "id": 2,
    },
    {
      "img":
          "https://cdn.shopvnb.com/img/600x360/uploads/tin_tuc/vnb-tan-binh-cn2_1744144207.webp",
      "title": "Lịch thi đấu cầu lông hôm nay",
      "date": "25-06-2025 10:30",
      "id": 3,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: newsList
          .map((news) => ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(news["img"] as String,
                      width: 60, height: 60, fit: BoxFit.cover),
                ),
                title: Text(
                  news["title"] as String,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(news["date"] as String),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  // Navigate to news detail
                  Navigator.pushNamed(
                    context,
                    '/news_detail',
                    arguments: {"id": news["id"]},
                  );
                },
              ))
          .toList(),
    );
  }
}
