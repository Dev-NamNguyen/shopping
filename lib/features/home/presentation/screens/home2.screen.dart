import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/cart/presentation/screens/show_room_cart.screen.dart';
import 'package:vnb_ban_hang/features/home/presentation/view_model/home.viewmodel.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';

class HomeScreen2 extends StatefulWidget {
  const HomeScreen2({super.key});

  @override
  State<HomeScreen2> createState() => _HomeScreen2State();
}

class _HomeScreen2State extends State<HomeScreen2> {
  late ProductViewModel _productViewModel;

  @override
  void initState() {
    super.initState();
    // Load products when screen initializes
    Future.microtask(() {
      _productViewModel.loadProducts();
    });
  }

  void _onSearchPressed() {
    Navigator.pushNamed(context, RouteNames.search);
  }

  @override
  Widget build(BuildContext context) {
    _productViewModel = context.watch<ProductViewModel>();

    final colors = context.resources.colors;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: colors.backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: SvgPicture.network(
          ConstantsApp.logoUrl,
          width: 40,
          height: 40,
          fit: BoxFit.cover,
        ),
        actions: [
          // Search icon appears with animation when search bar is scrolled out of view
          IconButton(
            key: const ValueKey('search_icon'),
            icon: Icon(Icons.search, color: colors.themeColor),
            onPressed: _onSearchPressed,
          ),
          ValueListenableBuilder<List<CartModel>>(
            valueListenable: CartManager().cartItems,
            builder: (context, cartItems, child) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ShowRoomCartScreen(),
                    ),
                  );
                },
                icon: Badge(
                  backgroundColor: colors.itemColor2,
                  isLabelVisible: cartItems.isNotEmpty,
                  textStyle: const TextStyle(color: Colors.white, fontSize: 10),
                  label: Text('${CartManager().getTotalQuantity()}'),
                  child: Icon(Icons.shopping_cart, color: colors.themeColor),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInDown(child: const HomeBannerSection()),
                const SizedBox(height: 16),
                FadeInUp(child: const HomeQuickActionsSection()),
                const SizedBox(height: 16),
                FadeInLeft(child: _buildSectionTitle("🔥 Sản phẩm hot")),
                const HomeHotProductsSection(),
                const SizedBox(height: 16),
                FadeInLeft(child: _buildSectionTitle("📰 Tin tức mới nhất")),
                const HomeNewsSection(),
                const SizedBox(height: 16),
                FadeInLeft(child: _buildSectionTitle("🛍️ Tất cả sản phẩm")),
                const SizedBox(height: 8),
              ],
            ),
          ),
          HomeProductGridSection(productViewModel: _productViewModel),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Banner Section Widget
class HomeBannerSection extends StatefulWidget {
  const HomeBannerSection({super.key});

  @override
  State<HomeBannerSection> createState() => _HomeBannerSectionState();
}

class _HomeBannerSectionState extends State<HomeBannerSection> {
  late HomeViewModel _homeViewModel;

  @override
  Widget build(BuildContext context) {
    _homeViewModel = context.watch<HomeViewModel>();

    return Container(
      margin: const EdgeInsets.all(16),
      height: 160,
      decoration: BoxDecoration(
        color: Colors.green.shade600,
        borderRadius: BorderRadius.circular(12),
        image: const DecorationImage(
          image: NetworkImage(
            'https://cdn.shopvnb.com/img/1920x640/uploads/slider/banner-sale-12_1695182579.webp',
          ),
          fit: BoxFit.fill,
        ),
      ),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: GestureDetector(
            onTap: () {
              // Navigate to registration page
              print("Register Now");
              _homeViewModel.setCurrentTab(
                3,
              ); // Assuming tab 3 is for registration
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.yellow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Đăng ký ngay',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.resources.colors.secondThemeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Quick Actions Section Widget
class HomeQuickActionsSection extends StatefulWidget {
  const HomeQuickActionsSection({super.key});

  @override
  State<HomeQuickActionsSection> createState() =>
      _HomeQuickActionsSectionState();
}

class _HomeQuickActionsSectionState extends State<HomeQuickActionsSection> {
  late HomeViewModel _homeViewModel;

  @override
  Widget build(BuildContext context) {
    _homeViewModel = context.watch<HomeViewModel>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _actionItem(
            Icons.sports_tennis,
            "Cửa hàng",
            action: () {
              print("Navigate to Shop");
              _homeViewModel.setCurrentTab(1);
            },
          ),
          _actionItem(Icons.location_on, "Địa điểm"),
          _actionItem(Icons.calendar_month, "Đặt lịch\ntập"),
          _actionItem(Icons.newspaper, "Tin tức &\nSự kiện"),
        ],
      ),
    );
  }

  Widget _actionItem(IconData icon, String title, {Function()? action}) {
    return GestureDetector(
      onTap: action ??
          () {
            // Default action can be defined here
            print("Action for $title");
          },
      child: Builder(
        builder: (context) {
          return Column(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor:
                    context.resources.colors.themeColor.withOpacity(0.9),
                child: Icon(
                  icon,
                  size: 28,
                  color: context.resources.colors.backgroundColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Hot Products Section Widget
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

// News Section Widget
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
          .map(
            (news) => ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  news["img"] as String,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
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
            ),
          )
          .toList(),
    );
  }
}

// Product Grid Section Widget
class HomeProductGridSection extends StatefulWidget {
  final ProductViewModel productViewModel;

  const HomeProductGridSection({super.key, required this.productViewModel});

  @override
  State<HomeProductGridSection> createState() => _HomeProductGridSectionState();
}

class _HomeProductGridSectionState extends State<HomeProductGridSection> {
  @override
  Widget build(BuildContext context) {
    final products = widget.productViewModel.product.products;

    if (widget.productViewModel.isLoading && products.isEmpty) {
      return const SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (products.isEmpty) {
      return const SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: Center(child: Text('Không có sản phẩm nào')),
        ),
      );
    }

    // Arrange products like in BrandDetailScreen: sale products in left column, regular in right
    final List<ProductModel> arrangedProducts = [];
    final saleProducts = products.where((p) => (p.discount ?? 0) > 0).toList();
    final regularProducts =
        products.where((p) => (p.discount ?? 0) == 0).toList();

    // Sort sale products by discount percentage (highest first)
    saleProducts.sort((a, b) => (b.discount ?? 0).compareTo(a.discount ?? 0));

    // Determine the maximum number of items to arrange
    int maxItems = saleProducts.length + regularProducts.length;
    int saleIndex = 0;
    int regularIndex = 0;

    // Fill positions: even (0,2,4...) = sale, odd (1,3,5...) = regular
    for (int i = 0; i < maxItems; i++) {
      if (i % 2 == 0) {
        // Even position (left column) - add sale product if available
        if (saleIndex < saleProducts.length) {
          arrangedProducts.add(saleProducts[saleIndex]);
          saleIndex++;
        } else {
          // No more sale products, use regular product
          if (regularIndex < regularProducts.length) {
            arrangedProducts.add(regularProducts[regularIndex]);
            regularIndex++;
          }
        }
      } else {
        // Odd position (right column) - add regular product if available
        if (regularIndex < regularProducts.length) {
          arrangedProducts.add(regularProducts[regularIndex]);
          regularIndex++;
        } else {
          // No more regular products, use sale product
          if (saleIndex < saleProducts.length) {
            arrangedProducts.add(saleProducts[saleIndex]);
            saleIndex++;
          }
        }
      }
    }

    return SliverPadding(
      padding: const EdgeInsets.all(8.0),
      sliver: SliverMasonryGrid.count(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childCount: arrangedProducts.length,
        itemBuilder: (context, index) {
          final product = arrangedProducts[index];
          return ProductCardWidget(product: product, index: index);
        },
      ),
    );
  }
}

// Product Card Widget
class ProductCardWidget extends StatefulWidget {
  final ProductModel product;
  final int index;

  const ProductCardWidget({
    super.key,
    required this.product,
    required this.index,
  });

  @override
  State<ProductCardWidget> createState() => _ProductCardWidgetState();
}

class _ProductCardWidgetState extends State<ProductCardWidget> {
  @override
  Widget build(BuildContext context) {
    final hasDiscount = (widget.product.discount ?? 0) > 0;
    final originalPrice = widget.product.price ?? 0.0;
    final finalPrice = hasDiscount
        ? originalPrice * (1 - (widget.product.discount ?? 0) / 100)
        : originalPrice;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Navigate to product detail
            print("Tapped on ${widget.product.name}");
            Navigator.pushNamed(
              context,
              RouteNames.productDetail,
              arguments: {
                'id': Uri.parse(widget.product.link ?? '').pathSegments.last,
              },
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image section
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      color: Colors.grey.shade50,
                      child: Image.network(
                        widget.product.imageUrl ??
                            "https://cdn.shopvnb.com/img/300x300/uploads/san_pham/vot-cau-long-vnb-v200-xanh-2.webp",
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Ảnh sản phẩm",
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Enhanced discount badge
                  if (hasDiscount)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.red.shade400, Colors.red.shade600],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          "-${widget.product.discount?.toInt()}%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  // Hot badge for sale products in left column (enhanced)
                  if (widget.index % 2 == 0 && hasDiscount)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade400,
                              Colors.orange.shade600,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              size: 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: 2),
                            Text(
                              "HOT",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              // Enhanced content section
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name with better typography
                    Text(
                      widget.product.name ?? "Sản phẩm",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Enhanced price section
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasDiscount) ...[
                                Text(
                                  convertValueToVND(originalPrice),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: Colors.grey.shade400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                              ],
                              Text(
                                convertValueToVND(finalPrice),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: hasDiscount
                                      ? Colors.red.shade600
                                      : Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Enhanced rating and sold section
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                size: 12,
                                color: Colors.amber.shade600,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                "4.${(widget.index % 9) + 1}",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.amber.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "Đã bán ${(widget.index + 1) * 12}",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
