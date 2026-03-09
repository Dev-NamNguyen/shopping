import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/features/product/data/models/brand_product.model.dart';

class PopularBrandCollection extends StatelessWidget {
  final BrandProduct brandProduct;
  const PopularBrandCollection({super.key, required this.brandProduct});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.08),
        //     blurRadius: 12,
        //     offset: const Offset(0, 4),
        //     spreadRadius: 0,
        //   ),
        // ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
        child: Column(
          children: [
            // Header Banner
            _buildBrandHeader(),

            // Product Grid
            _buildProductGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    final banner = {
      "victor":
          "https://cdn-5c84bc36-b681cbc1.mysagestore.com/a674d2192d65bfe4ff4891ff547adcbb/contents/carousel/1689126740-victor_ars100x_banner1.jpg",
      "yonex":
          "https://cdn.shopvnb.com/img/1920x640/uploads/slider/thiet-ke-chua-co-ten-12_1727137763.webp",
      "lining":
          "https://m.media-amazon.com/images/S/stores-image-uploads-na-prod/c/AmazonStores/ATVPDKIKX0DER/7b9910341e6b9f0b7ececa68562231aa.w3000.h600._CR0%2C0%2C3000%2C600_SX1500_.jpg",
      "mizuno":
          "https://www.setel.com/PETRONAS-Shop/_next/image?url=https%3A%2F%2Fprod-api-catalogues-banners.setel.com%2Fimages%2FMIZUNO_PMO25-Catalogue%20Banner_Mobile-20250109-022452.png&w=3840&q=75",
      "asics":
          "https://noahsports.in/cdn/shop/collections/Banner_2_a3539105-47f9-465a-88d3-285fb2be7a06.webp?v=1686571961",
    };

    return SizedBox(
      width: double.infinity,
      height: 70,
      // decoration: BoxDecoration(
      //   // gradient: LinearGradient(
      //   //   colors: [
      //   //     Colors.pink.shade400,
      //   //     Colors.purple.shade300,
      //   //     Colors.orange.shade300,
      //   //   ],
      //   //   begin: Alignment.topLeft,
      //   //   end: Alignment.bottomRight,
      //   // ),
      //   borderRadius: const BorderRadius.only(
      //     topLeft: Radius.circular(10),
      //     topRight: Radius.circular(10),
      //   ),
      // ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(5),
            topRight: Radius.circular(5),
          ),
          image: DecorationImage(
            image: NetworkImage(
              banner[brandProduct.brandName.toLowerCase()] ??
                  'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=500',
            ),
            fit: BoxFit.cover,
            // opacity: 0.2,
          ),
        ),
      ),
      // child: Stack(
      //   children: [
      //     // Decorative pattern overlay
      //     Positioned(
      //       top: 0,
      //       left: 0,
      //       right: 0,
      //       bottom: 0,
      //       child: Container(
      //         width: double.infinity,
      //         decoration: BoxDecoration(
      //           borderRadius: const BorderRadius.only(
      //             topLeft: Radius.circular(16),
      //             topRight: Radius.circular(16),
      //           ),
      //           image: DecorationImage(
      //             image: NetworkImage(
      //               banner[brandProduct.brandName.toLowerCase()] ??
      //                   'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=500',
      //             ),
      //             fit: BoxFit.cover,
      //             opacity: 0.2,
      //           ),
      //         ),
      //       ),
      //     ),

      //     // Main content
      //     Padding(
      //       padding: const EdgeInsets.all(16),
      //       child: Text(
      //         brandProduct.brandName,
      //         style: TextStyle(
      //           color: Colors.white,
      //           fontSize: 18,
      //           fontWeight: FontWeight.bold,
      //         ),
      //       ),
      //       // child: Row(
      //       //   crossAxisAlignment: CrossAxisAlignment.center,
      //       //   children: [
      //       //     Expanded(
      //       //       child: Column(
      //       //         crossAxisAlignment: CrossAxisAlignment.start,
      //       //         mainAxisAlignment: MainAxisAlignment.center,
      //       //         children: [
      //       //           Row(
      //       //             children: [
      //       //               Icon(
      //       //                 Icons.local_fire_department,
      //       //                 color: Colors.white,
      //       //                 size: 18,
      //       //               ),
      //       //               const SizedBox(width: 4),
      //       //               Text(
      //       //                 "THƯƠNG HIỆU",
      //       //                 style: TextStyle(
      //       //                   color: Colors.white,
      //       //                   fontSize: 14,
      //       //                   fontWeight: FontWeight.bold,
      //       //                   letterSpacing: 0.5,
      //       //                 ),
      //       //               ),
      //       //               const SizedBox(width: 8),
      //       //               Container(
      //       //                 padding: const EdgeInsets.symmetric(
      //       //                     horizontal: 6, vertical: 2),
      //       //                 decoration: BoxDecoration(
      //       //                   color: Colors.blue.shade600,
      //       //                   borderRadius: BorderRadius.circular(8),
      //       //                 ),
      //       //                 child: Text(
      //       //                   "HOT",
      //       //                   style: TextStyle(
      //       //                     color: Colors.white,
      //       //                     fontSize: 10,
      //       //                     fontWeight: FontWeight.bold,
      //       //                   ),
      //       //                 ),
      //       //               ),
      //       //             ],
      //       //           ),
      //       //           const SizedBox(height: 4),
      //       //           Text(
      //       //             "BỘ SƯU TẬP NỔI BẬT",
      //       //             style: TextStyle(
      //       //               color: Colors.white,
      //       //               fontSize: 16,
      //       //               fontWeight: FontWeight.bold,
      //       //               shadows: [
      //       //                 Shadow(
      //       //                   color: Colors.black.withOpacity(0.3),
      //       //                   offset: Offset(1, 1),
      //       //                   blurRadius: 2,
      //       //                 ),
      //       //               ],
      //       //             ),
      //       //           ),
      //       //         ],
      //       //       ),
      //       //     ),

      //       //     // Brand logos
      //       //     Column(
      //       //       mainAxisAlignment: MainAxisAlignment.center,
      //       //       children: [
      //       //         Row(
      //       //           children: [
      //       //             _buildBrandLogo('MAYBELLINE'),
      //       //             const SizedBox(width: 4),
      //       //             _buildBrandLogo('GARNIER'),
      //       //           ],
      //       //         ),
      //       //         const SizedBox(height: 4),
      //       //         Text(
      //       //           "+50 thương hiệu",
      //       //           style: TextStyle(
      //       //             color: Colors.white,
      //       //             fontSize: 10,
      //       //             fontWeight: FontWeight.w500,
      //       //           ),
      //       //         ),
      //       //       ],
      //       //     ),
      //       //   ],
      //       // ),
      //     ),
      //   ],
      // ),
    );
  }

  Widget _buildBrandLogo(String brandName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        brandName,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Product cards row
          SizedBox(
            height: 260,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: brandProduct.products.length.clamp(0, 4),
              itemBuilder: (context, index) {
                final product = brandProduct.products[index];
                return _buildProductCard(context, product, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, dynamic product, int index) {
    // Sample discount percentages
    final discounts = [24, 21, 18, 15];
    final discount = discounts[index % discounts.length];
    final originalPrice = (product.price ?? 100000) * (100 + discount) ~/ 100;

    return GestureDetector(
      onTap: () {
        final productId = Uri.parse(product.link ?? "").pathSegments.last;
        Navigator.pushNamed(
          context,
          RouteNames.productDetail,
          arguments: {"id": productId},
        );
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image with discount badge
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                  ),
                  child: Container(
                    height: 110,
                    width: double.infinity,
                    child: Image.network(
                      product.imageUrl ?? 'https://via.placeholder.com/150x110',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade100,
                        child: Icon(
                          Icons.image,
                          color: Colors.grey.shade400,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),

                // Discount badge - top left
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      "-$discount%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                // Rating badge - bottom left
                Positioned(
                  bottom: 4,
                  left: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, color: Colors.white, size: 8),
                        const SizedBox(width: 1),
                        Text(
                          "4.8",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Heart icon - top right
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.favorite_border,
                      size: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),

            // Product info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Brand/Shopee tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        "Mall",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Product name
                    Expanded(
                      child: Text(
                        product.name ?? "Sản phẩm chất lượng cao",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          height: 1.2,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Price section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Current price
                        Text(
                          "${convertValueToVND(product.price ?? 100000).replaceAll('₫', '')}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade600,
                          ),
                        ),

                        // Original price with strikethrough
                        Text(
                          "₫${convertValueToVND(originalPrice).replaceAll('₫', '')}",
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Sold count
                    Text(
                      "Đã bán ${(index + 1) * 147}",
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
