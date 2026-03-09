import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';

// BrandListScreen - Trang danh sách tất cả thương hiệu
class BrandListScreen extends StatelessWidget {
  const BrandListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final allBrands = [
      {
        "logo":
            "https://1000logos.net/wp-content/uploads/2024/02/Yonex-Logo.jpg",
        "name": "Yonex",
        "description": "Thương hiệu cầu lông hàng đầu Nhật Bản",
      },
      {
        "logo":
            "https://inkythuatso.com/uploads/images/2021/12/logo-lining-inkythuatso-21-14-56-33.jpg",
        "name": "Lining",
        "description": "Thương hiệu thể thao nổi tiếng Trung Quốc",
      },
      {
        "logo":
            "https://badmintonoceania.org/wp-content/uploads/2016/12/36080120_1_O-e1499248108190-800x400.jpg",
        "name": "Victor",
        "description": "Chuyên gia về vợt cầu lông",
      },
      {
        "logo":
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQbB721fs8wKEvpFV2Dz-B_8_xQ3RrTEgdZ7w&s",
        "name": "Kumpoo",
        "description": "Thương hiệu cầu lông Malaysia",
      },
      {
        "logo":
            "https://triplepointsports.com/cdn/shop/articles/apacs-logo2.jpg?v=1675423978",
        "name": "Apacs",
        "description": "Thương hiệu cầu lông chất lượng cao",
      },
      {
        "logo":
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQKoGpgr3Fawzg6cwMVM2FrcRxA6hgkq11qUw&s",
        "name": "Mizuno",
        "description": "Thương hiệu thể thao Nhật Bản",
      },
      {
        "logo": "https://cdn.shopvnb.com/themes/images/logo.svg",
        "name": "VNB",
        "description": "Thương hiệu cầu lông Việt Nam",
      },
      {
        "logo":
            "https://badmintonracketreview.com/wp-content/uploads/product/2022/12/193-1935508_kawasaki-badminton-logo-png-transparent-png.png.jpeg",
        "name": "Kawasaki",
        "description": "Thương hiệu cầu lông Nhật Bản",
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "Tất cả thương hiệu",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: allBrands.length,
          itemBuilder: (context, index) {
            final brand = allBrands[index];
            return InkWell(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  RouteNames.brandCollection,
                  arguments: {
                    "brandName": brand['name']!,
                    "logoUrl": brand['logo']!,
                  },
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 80,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Image.network(
                          brand['logo']!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey.shade400,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        brand['name']!,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        brand['description']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
