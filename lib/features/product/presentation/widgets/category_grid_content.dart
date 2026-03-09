import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/brand_list.dart';

class CategoryGridContent extends StatelessWidget {
  final List<String> subCategories;

  const CategoryGridContent({super.key, required this.subCategories});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildSubCategoriesGrid(),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildBrandsSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildSubCategoriesGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: MasonryGridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        itemCount: subCategories.length,
        itemBuilder: (context, index) {
          final subCategory = subCategories[index];
          return _AnimatedWaveItem(
            child: _buildSubCategoryItem(subCategory),
            delay: Duration(milliseconds: 80 * index),
          );
        },
      ),
    );
  }

  Widget _buildSubCategoryItem(String subCategory) {
    return GestureDetector(
      onTap: () {
        // Handle subcategory selection
      },
      child: Builder(
        builder: (context) {
          final colors = context.resources.colors;
          return Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.themeColor.withOpacity(0.7),
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 14,
                ),
                child: Text(
                  subCategory,
                  textAlign: TextAlign.center,
                  // maxLines: 2,
                  // overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF232B1A),
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBrandsSection() {
    // final brands = _getFavoriteBrands();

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

    return Builder(
      builder: (context) {
        final colors = context.resources.colors;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Thương hiệu ưa chuộng",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: colors.itemColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BrandListScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Tất cả",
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
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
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
      },
    );
  }
}

// Widget _buildBrandItem(Map<String, dynamic> brand) {
//   return GestureDetector(
//     onTap: () {
//       // Handle brand selection
//     },
//     child: Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade200),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             child: brand['logo'] != null
//                 ? Image.asset(
//                     brand['logo'] as String,
//                     width: 40,
//                     height: 40,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) => Container(
//                       width: 40,
//                       height: 40,
//                       decoration: BoxDecoration(
//                         color: (brand['color'] as Color).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Center(
//                         child: Text(
//                           (brand['name'] as String)
//                               .substring(0, 1)
//                               .toUpperCase(),
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: brand['color'] as Color,
//                           ),
//                         ),
//                       ),
//                     ),
//                   )
//                 : Container(
//                     width: 40,
//                     height: 40,
//                     decoration: BoxDecoration(
//                       color: (brand['color'] as Color).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Center(
//                       child: Text(
//                         (brand['name'] as String).substring(0, 1).toUpperCase(),
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: brand['color'] as Color,
//                         ),
//                       ),
//                     ),
//                   ),
//           ),
//           Text(
//             brand['name'] as String,
//             textAlign: TextAlign.center,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.w500,
//               color: Colors.black87,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// Widget _buildProductGrid(BuildContext context) {
//   return Column(
//     crossAxisAlignment: CrossAxisAlignment.start,
//     children: [
//       const Padding(
//         padding: EdgeInsets.symmetric(horizontal: 16),
//         child: Text(
//           "Sản phẩm",
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: Colors.black87,
//           ),
//         ),
//       ),
//       const SizedBox(height: 12),
//       _buildProductGridContent(context),
//     ],
//   );
// }

// Widget _buildProductGridContent(BuildContext context) {
//   // if (isLoading && products.isEmpty) {
//   //   return _buildLoadingGrid();
//   // }

//   // if (products.isEmpty) {
//   //   return _buildEmptyState();
//   // }

//   return MasonryGridView.count(
//     shrinkWrap: true,
//     physics: const NeverScrollableScrollPhysics(),
//     crossAxisCount: 2,
//     mainAxisSpacing: 12,
//     crossAxisSpacing: 12,
//     padding: const EdgeInsets.symmetric(horizontal: 16),
//     itemCount: products.length + (isLoading ? 2 : 0), // Add loading items
//     itemBuilder: (context, index) {
//       if (index >= products.length) {
//         return _buildLoadingProductCard();
//       }

//       final product = products[index];
//       return _buildProductCard(context, product, index);
//     },
//   );
// }

// Widget _buildLoadingGrid() {
//   return MasonryGridView.count(
//     shrinkWrap: true,
//     physics: const NeverScrollableScrollPhysics(),
//     crossAxisCount: 2,
//     mainAxisSpacing: 12,
//     crossAxisSpacing: 12,
//     padding: const EdgeInsets.symmetric(horizontal: 16),
//     itemCount: 6,
//     itemBuilder: (context, index) => _buildLoadingProductCard(),
//   );
// }

// Widget _buildLoadingProductCard() {
//   return Container(
//     height: 250,
//     decoration: BoxDecoration(
//       color: Colors.grey.shade100,
//       borderRadius: BorderRadius.circular(16),
//     ),
//     child: Column(
//       children: [
//         Expanded(
//           flex: 3,
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.grey.shade200,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(16),
//                 topRight: Radius.circular(16),
//               ),
//             ),
//           ),
//         ),
//         Expanded(
//           flex: 2,
//           child: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   height: 16,
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade300,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Container(
//                   height: 12,
//                   width: 80,
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade300,
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// Widget _buildEmptyState() {
//   return Center(
//     child: Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Icon(
//           Icons.inventory_2_outlined,
//           size: 80,
//           color: Colors.grey.shade400,
//         ),
//         const SizedBox(height: 16),
//         Text(
//           "Không có sản phẩm",
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//             color: Colors.grey.shade600,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           "Thử chọn danh mục khác",
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.grey.shade500,
//           ),
//         ),
//       ],
//     ),
//   );
// }

// Widget _buildProductCard(
//     BuildContext context, ProductModel product, int index) {
//   final hasDiscount = (product.discount ?? 0) > 0;
//   final originalPrice = product.price ?? 0.0;
//   final finalPrice = hasDiscount
//       ? originalPrice * (1 - (product.discount ?? 0) / 100)
//       : originalPrice;

//   return Container(
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withOpacity(0.08),
//           blurRadius: 12,
//           offset: const Offset(0, 4),
//         ),
//       ],
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Product Image
//         Stack(
//           children: [
//             ClipRRect(
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(16),
//                 topRight: Radius.circular(16),
//               ),
//               child: Container(
//                 height: 160,
//                 width: double.infinity,
//                 child: Image.network(
//                   product.imageUrl ?? "https://via.placeholder.com/200",
//                   fit: BoxFit.cover,
//                   errorBuilder: (context, error, stackTrace) => Container(
//                     color: Colors.grey.shade200,
//                     child: Icon(
//                       Icons.image_outlined,
//                       size: 40,
//                       color: Colors.grey.shade400,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             // Discount Badge
//             if (hasDiscount)
//               Positioned(
//                 top: 8,
//                 left: 8,
//                 child: Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Colors.red.shade400, Colors.red.shade600],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     "-${product.discount}%",
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 12,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//             // Favorite Button
//             Positioned(
//               top: 8,
//               right: 8,
//               child: Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.9),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Icon(
//                   Icons.favorite_border,
//                   size: 16,
//                   color: Colors.grey.shade600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         // Product Info
//         Padding(
//           padding: const EdgeInsets.all(12),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Product Name
//               Text(
//                 product.name ?? "Sản phẩm ${index + 1}",
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   height: 1.3,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               // Rating
//               Row(
//                 children: [
//                   ...List.generate(5, (starIndex) {
//                     return Icon(
//                       starIndex < 4 ? Icons.star : Icons.star_border,
//                       size: 14,
//                       color: Colors.amber,
//                     );
//                   }),
//                   const SizedBox(width: 4),
//                   Text(
//                     "4.${(index % 9) + 1}",
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               // Price
//               Row(
//                 children: [
//                   if (hasDiscount) ...[
//                     Text(
//                       convertValueToVND(originalPrice),
//                       style: TextStyle(
//                         fontSize: 12,
//                         decoration: TextDecoration.lineThrough,
//                         color: Colors.grey.shade500,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                   ],
//                   Text(
//                     convertValueToVND(finalPrice),
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: hasDiscount
//                           ? Colors.red.shade600
//                           : Colors.blue.shade600,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

// IconData _getCategoryIcon(String category) {
//   switch (category.toLowerCase()) {
//     case 'vot':
//     case 'racket':
//       return Icons.sports_tennis;
//     case 'giay':
//     case 'shoes':
//       return Icons.sports_handball;
//     case 'quan ao':
//     case 'clothes':
//       return Icons.checkroom;
//     case 'phu kien':
//     case 'accessories':
//       return Icons.sports_kabaddi;
//     default:
//       return Icons.category;
//   }
// }

// String _getCategoryTitle(String category) {
//   switch (category.toLowerCase()) {
//     case 'vot':
//       return 'Vợt Cầu Lông';
//     case 'giay':
//       return 'Giày Cầu Lông';
//     case 'quan ao':
//       return 'Quần Áo Thể Thao';
//     case 'phu kien':
//       return 'Phụ Kiện';
//     default:
//       return 'Tất cả sản phẩm';
//   }
// }

// List<String> _getSubCategories(String category) {
//   switch (category.toLowerCase()) {
//     case 'vot':
//       return ['Tất cả', 'Yonex', 'Victor', 'Lining', 'Mizuno'];
//     case 'giay':
//       return ['Tất cả', 'Nam', 'Nữ', 'Trẻ em'];
//     case 'quan ao':
//       return ['Tất cả', 'Áo', 'Quần', 'Váy'];
//     case 'phu kien':
//       return ['Tất cả', 'Cầu', 'Túi', 'Băng đô'];
//     default:
//       return ['Tất cả', 'Mới nhất', 'Bán chạy', 'Giá tốt'];
//   }
// }

// List<Map<String, dynamic>> _getSubCategoriesForGrid(String category) {
//   switch (category.toLowerCase()) {
//     case 'racket':
//       return [
//         {'name': 'Vợt Power', 'icon': Icons.sports_tennis, 'color': Colors.red},
//         {
//           'name': 'Vợt Control',
//           'icon': Icons.sports_tennis,
//           'color': Colors.blue
//         },
//         {
//           'name': 'Vợt Balance',
//           'icon': Icons.sports_tennis,
//           'color': Colors.green
//         },
//         {
//           'name': 'Vợt Speed',
//           'icon': Icons.sports_tennis,
//           'color': Colors.orange
//         },
//         {
//           'name': 'Vợt Junior',
//           'icon': Icons.sports_tennis,
//           'color': Colors.purple
//         },
//         {'name': 'Vợt Pro', 'icon': Icons.sports_tennis, 'color': Colors.teal},
//       ];
//     case 'giay':
//       return [
//         {
//           'name': 'Giày Nam',
//           'icon': Icons.sports_handball,
//           'color': Colors.blue
//         },
//         {
//           'name': 'Giày Nữ',
//           'icon': Icons.sports_handball,
//           'color': Colors.pink
//         },
//         {
//           'name': 'Giày Trẻ em',
//           'icon': Icons.sports_handball,
//           'color': Colors.orange
//         },
//         {
//           'name': 'Giày Chuyên nghiệp',
//           'icon': Icons.sports_handball,
//           'color': Colors.red
//         },
//         {
//           'name': 'Giày Tập luyện',
//           'icon': Icons.sports_handball,
//           'color': Colors.green
//         },
//         {
//           'name': 'Giày Giải trí',
//           'icon': Icons.sports_handball,
//           'color': Colors.purple
//         },
//       ];
//     case 'quan ao':
//       return [
//         {'name': 'Áo Thun', 'icon': Icons.checkroom, 'color': Colors.blue},
//         {'name': 'Quần Short', 'icon': Icons.checkroom, 'color': Colors.green},
//         {'name': 'Váy Tennis', 'icon': Icons.checkroom, 'color': Colors.pink},
//         {'name': 'Áo Khoác', 'icon': Icons.checkroom, 'color': Colors.orange},
//         {'name': 'Set Đồ', 'icon': Icons.checkroom, 'color': Colors.purple},
//         {'name': 'Phụ kiện', 'icon': Icons.checkroom, 'color': Colors.teal},
//       ];
//     case 'phu kien':
//       return [
//         {'name': 'Cầu Lông', 'icon': Icons.sports_kabaddi, 'color': Colors.red},
//         {'name': 'Túi Vợt', 'icon': Icons.shopping_bag, 'color': Colors.blue},
//         {'name': 'Băng Đô', 'icon': Icons.headset, 'color': Colors.green},
//         {'name': 'Tất Thể Thao', 'icon': Icons.style, 'color': Colors.orange},
//         {'name': 'Găng Tay', 'icon': Icons.pan_tool, 'color': Colors.purple},
//         {
//           'name': 'Khăn Thể Thao',
//           'icon': Icons.dry_cleaning,
//           'color': Colors.teal
//         },
//       ];
//     default:
//       return [
//         {
//           'name': 'Sản phẩm Mới',
//           'icon': Icons.new_releases,
//           'color': Colors.red
//         },
//         {'name': 'Bán Chạy', 'icon': Icons.trending_up, 'color': Colors.green},
//         {'name': 'Giảm Giá', 'icon': Icons.local_offer, 'color': Colors.orange},
//         {'name': 'Cao Cấp', 'icon': Icons.star, 'color': Colors.purple},
//         {'name': 'Phổ Biến', 'icon': Icons.favorite, 'color': Colors.pink},
//         {
//           'name': 'Khuyến Mãi',
//           'icon': Icons.card_giftcard,
//           'color': Colors.blue
//         },
//       ];
//   }
// }

// List<Map<String, dynamic>> _getFavoriteBrands() {
//   return [
//     {'name': 'Yonex', 'logo': null, 'color': Colors.red},
//     {'name': 'Victor', 'logo': null, 'color': Colors.blue},
//     {'name': 'Lining', 'logo': null, 'color': Colors.green},
//     {'name': 'Mizuno', 'logo': null, 'color': Colors.orange},
//     {'name': 'Adidas', 'logo': null, 'color': Colors.black},
//     {'name': 'Nike', 'logo': null, 'color': Colors.grey},
//     {'name': 'Kawasaki', 'logo': null, 'color': Colors.purple},
//     {'name': 'Forza', 'logo': null, 'color': Colors.teal},
//   ];
// }

class _AnimatedWaveItem extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const _AnimatedWaveItem({required this.child, required this.delay});

  @override
  State<_AnimatedWaveItem> createState() => _AnimatedWaveItemState();
}

class _AnimatedWaveItemState extends State<_AnimatedWaveItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.elasticOut)).animate(_controller);
    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, (1 - _animation.value) * 40),
          child: Transform.scale(
            scale: 0.9 + 0.1 * _animation.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}
