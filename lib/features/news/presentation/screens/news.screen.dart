import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/features/news/presentation/widgets/news_card.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // Nội dung danh sách bài viết
          Expanded(
            child: ListView(
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      RouteNames.newsDetail,
                      arguments: {
                        "id": 1, // Example argument
                      }, // Example argument
                    );
                  },
                  child: const NewsCard(
                    imageUrl:
                        'https://cdn.shopvnb.com/img/600x360/uploads/tin_tuc/vnb-tan-binh-cn2_1744144207.webp', // Thay ảnh thật ở đây
                    title:
                        'Hân Hoan Khai Trương Cửa Hàng Thể Thao VNB Thanh Trì Với Vô Vàn Khuyến Mãi Đang Chờ Đón Các...',
                    dateTime: '09-06-2025 16:46',
                    description:
                        'VNB Thanh Trì là chi nhánh tiếp theo tại Hà Nội nhằm phục vụ nhu cầu thể thao đang ngày càng phát tr...',
                  ),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      RouteNames.newsDetail,
                      arguments: {
                        "id": 2, // Example argument
                      }, // Example argument
                    );
                  },
                  child: const NewsCard(
                    imageUrl:
                        'https://cdn.shopvnb.com/img/600x360/uploads/tin_tuc/vnb-tan-binh-cn2_1744144207.webp', // Thay ảnh thật ở đây
                    title:
                        'Khám Phá Sân Cầu Lông Nguyễn Trọng Quyền Uy Tín Và Chất Lượng Đáng Để Trải Nghiệm Nhất Tại Quận...',
                    dateTime: '18-06-2025 14:43',
                    description:
                        'Bạn đang tìm kiếm một địa chỉ chơi cầu lông uy tín, chất lượng và đáng để trải nghiệm tại Hà Nội? Sân Nguyễn Trọng Quyền là một lựa chọn lý tưởng...',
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
