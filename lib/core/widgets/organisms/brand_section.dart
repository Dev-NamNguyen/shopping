import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/brand_list.dart';

class BrandSection extends StatelessWidget {
  const BrandSection({super.key});

  @override
  Widget build(BuildContext context) {
    final brands = [
      {
        "logo":
            "https://1000logos.net/wp-content/uploads/2024/02/Yonex-Logo.jpg",
        "name": "Yonex",
      },
      {
        "logo":
            "https://inkythuatso.com/uploads/images/2021/12/logo-lining-inkythuatso-21-14-56-33.jpg",
        "name": "Lining",
      },
      {
        "logo":
            "https://badmintonoceania.org/wp-content/uploads/2016/12/36080120_1_O-e1499248108190-800x400.jpg",
        "name": "Victor",
      },
      {
        "logo":
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQbB721fs8wKEvpFV2Dz-B_8_xQ3RrTEgdZ7w&s",
        "name": "Kumpoo",
      },
      {
        "logo":
            "https://triplepointsports.com/cdn/shop/articles/apacs-logo2.jpg?v=1675423978",
        "name": "Apacs",
      },
      {
        "logo":
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQKoGpgr3Fawzg6cwMVM2FrcRxA6hgkq11qUw&s",
        "name": "Mizuno",
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "THƯƠNG HIỆU ƯA CHUỘNG",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.red.shade600,
                  letterSpacing: 0.5,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BrandListScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Xem tất cả",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: brands.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RouteNames.brandCollection,
                    arguments: {
                      "brandName": brands[index]['name']!,
                      "logoUrl": brands[index]['logo']!,
                    },
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 40,
                        width: 60,
                        child: Image.network(
                          brands[index]['logo']!,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.broken_image_outlined,
                              color: Colors.grey.shade400,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        brands[index]['name']!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
