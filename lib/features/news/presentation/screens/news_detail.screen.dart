import 'package:flutter/material.dart';

class NewsDetailScreen extends StatelessWidget {
  final int newsId;
  const NewsDetailScreen({super.key, required this.newsId});

  @override
  Widget build(BuildContext context) {
    print("News ID: $newsId");
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tiêu đề
          const Text(
            "Khai Trương Cửa hàng thể thao VNB Tân Bình CN 2 - Với không gian mua sắm hiện đại",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Thông tin phụ
          const Row(
            children: [
              Icon(Icons.access_time, size: 18, color: Colors.grey),
              SizedBox(width: 4),
              Text("09-04-2025 14:04", style: TextStyle(color: Colors.grey)),
              SizedBox(width: 12),
              Icon(Icons.account_circle, size: 18, color: Colors.grey),
              SizedBox(width: 4),
              Text("VNBSports", style: TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),

          // Đoạn mô tả đầu
          RichText(
            text: const TextSpan(
              style: TextStyle(color: Colors.black, height: 1.5),
              children: [
                TextSpan(text: "Bài viết được "),
                TextSpan(
                  text: "ShopVNB - Hệ thống shop cầu lông",
                  style: TextStyle(color: Colors.red),
                ),
                TextSpan(
                    text:
                        " hàng đầu Việt Nam với hơn 1 Super Center, 5 shop Premium và 72 chi nhánh trên toàn quốc kiểm duyệt và chia sẻ."),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Nội dung chính
          const Text(
            "Cửa hàng thể thao VNB Tân Bình CN2 không chỉ là nơi bạn có thể tìm thấy những sản phẩm cầu lông chính hãng mà còn là một điểm đến lý tưởng cho những người đam mê Tennis và Pickleball. Shop VNB Tân Bình CN2 với không gian sang trọng và rộng lớn khiến cho bạn cảm thấy thoải mái và chuyên nghiệp khi đến với cửa hàng. Hãy cùng tham gia ngày khai trương của cửa hàng thể thao thứ 2 tại Tân Bình và trải nghiệm mua sắm tại nơi đây.",
            style: TextStyle(height: 1.6),
          ),
          const SizedBox(height: 16),

          // Ảnh minh họa
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: FadeInImage.assetNetwork(
              placeholder:
                  'assets/icons/black_logo.png', // Thay bằng ảnh local của bạn
              image:
                  'https://cdn.shopvnb.com/img/600x360/uploads/tin_tuc/vnb-tan-binh-cn2_1744144207.webp', // Thay bằng link ảnh thật
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
