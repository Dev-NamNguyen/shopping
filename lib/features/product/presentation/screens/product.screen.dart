import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/mixins/lifecycle_aware.mixin.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/widgets/organisms/policy_banner.dart';
import 'package:vnb_ban_hang/core/widgets/organisms/zalo_direct.dart';
import 'package:vnb_ban_hang/core/widgets/organisms/custom_search_bar.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/cart/presentation/screens/show_room_cart.screen.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/brand_product.entity.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/brand_list.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/category_content.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/flash_sale_compact_widget.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/popular_brand_collection.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/product_grid.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen>
    with LifecycleAwareMixin {
  final ScrollController _scrollController = ScrollController();
  late ProductViewModel productViewModel;
  final ValueNotifier<BrandProductEntity?> _brandPDNotifier =
      ValueNotifier<BrandProductEntity?>(null);

  @override
  void initState() {
    super.initState();

    // Setup scroll listener for pagination
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 1000 &&
          mounted) {
        // Use loadMoreProducts method from ViewModel
        productViewModel.loadMoreProducts();
      }
    });
  }

  @override
  void didChangeDependencies() async {
    super.didChangeDependencies();

    productViewModel = context.read<ProductViewModel>();

    // Initialize data only once
    if (!productViewModel.isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        productViewModel.initialize();
        _brandPDNotifier.value =
            await productViewModel.fetchPopularBrandCollection();
        print(
          "🚀 ~ ProductScreen ~ didChangeDependencies ~ _brandPDNotifier: ${_brandPDNotifier.value!.brandProducts.length} brands loaded",
        );
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void onScreenResumed() {
    super.onScreenResumed();
    // Refresh data when screen resumes

    // Optionally refresh data when screen becomes active
    if (productViewModel.isInitialized && isScreenActive) {
      // productViewModel.refreshData(); // Uncomment if you want to refresh
    }
  }

  @override
  void onScreenPaused() {
    super.onScreenPaused();
    // Handle screen pause - cancel any ongoing API calls or timers here

    // Cancel any ongoing API calls or timers here
    // productViewModel.cancelOngoingRequests(); // Implement if needed
  }

  Future<void> _handleCategorySelection(String category) async {
    await productViewModel.selectCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    productViewModel = context.watch<ProductViewModel>();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: false,
        backgroundColor: colors.itemColor2,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: SimpleSearchDisplay(
          hintText: 'Tìm kiếm',
          onPressed: () {
            Navigator.pushNamed(context, RouteNames.search);
          },
        ),
        actions: [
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
                  backgroundColor: colors.themeColor,
                  isLabelVisible: cartItems.isNotEmpty,
                  textStyle: const TextStyle(color: Colors.white, fontSize: 10),
                  label: Text('${CartManager().getTotalQuantity()}'),
                  child: Icon(
                    Icons.shopping_cart,
                    color: colors.backgroundColor,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildBanner(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: PolicyBanner(),
            ),

            const SizedBox(height: 20),
            // Flash Sale Section - Compact version for product page.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: FlashSaleCompactWidget(
                maxItems: 6,
                onViewAll: () {
                  Navigator.pushNamed(context, RouteNames.flashSale);
                },
              ),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: CategoryContent(),
            ),
            const SizedBox(height: 10),
            _buildPopularProducts(),
            const SizedBox(height: 16),

            _buildContent(),
          ],
        ),
      ),
      floatingActionButton: const ZaloDirect(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildPopularProducts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            "SẢN PHẨM NỔI BẬT",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.red.shade600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_brandPDNotifier.value != null &&
            _brandPDNotifier.value!.brandProducts.isNotEmpty)
          ValueListenableBuilder<BrandProductEntity?>(
            valueListenable: _brandPDNotifier,
            builder: (context, brandProductEntity, child) {
              return Column(
                children: brandProductEntity!.brandProducts
                    .map(
                      (brandProduct) =>
                          PopularBrandCollection(brandProduct: brandProduct),
                    )
                    .toList(),
              );
            },
          ),
      ],
    );
  }

  Widget _buildBanner() {
    final bannerImages = [
      "assets/product_banner/banner6.webp",
      "assets/product_banner/banner7.avif",
      "assets/product_banner/banner5.png",
      "assets/product_banner/banner4.webp",
      "assets/product_banner/banner3.webp",
      "assets/product_banner/banner2.webp",
      "assets/product_banner/banner1.webp",
    ];

    return CarouselSlider(
      carouselController: CarouselSliderController(),
      items: bannerImages.map((imageUrl) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          height: 140,
          decoration: BoxDecoration(
            color: Colors.green.shade600,
            image: DecorationImage(
              alignment: Alignment.center,
              image: AssetImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        );
      }).toList(),
      options: CarouselOptions(
        height: 130.0,
        enlargeCenterPage: true,
        autoPlay: true,
        aspectRatio: 16 / 9,
        autoPlayCurve: Curves.fastOutSlowIn,
        enableInfiniteScroll: true,
        autoPlayAnimationDuration: const Duration(milliseconds: 1600),
        viewportFraction: 1.0,
      ),
    );
  }

  Widget _buildContent() {
    // Initial loading state
    if (!productViewModel.isInitialized ||
        (productViewModel.displayedProducts.isEmpty &&
            productViewModel.isLoading)) {
      return _buildInitialLoading();
    }

    // No products found
    if (productViewModel.displayedProducts.isEmpty &&
        !productViewModel.isLoading) {
      return _buildEmptyState();
    }

    // Products grid with pagination loading
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            "GỢI Ý CHO HÔM NAY",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.red.shade600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: ProductGrid(),
        ),
        if (productViewModel.isLoadingMore) _buildPaginationLoading(),
        if (productViewModel.isLoading && !productViewModel.isLoadingMore)
          _buildCategoryLoading(),
      ],
    );
  }

  Widget _buildInitialLoading() {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.grey.shade50],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Center(
              child: SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation(Colors.orange),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Đang tải sản phẩm...",
            style: TextStyle(
              fontSize: 18,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Vui lòng chờ một chút",
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 350,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.grey.shade50],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: Colors.grey.shade200, width: 2),
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 50,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Không tìm thấy sản phẩm",
            style: TextStyle(
              fontSize: 20,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Thử chọn danh mục khác hoặc quay lại sau",
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.shade200, width: 1),
            ),
            child: Text(
              "💡 Tip: Thử tìm kiếm với từ khóa khác",
              style: TextStyle(
                fontSize: 14,
                color: Colors.orange.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationLoading() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(Colors.orange),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Đang tải thêm sản phẩm...",
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryLoading() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.grey.shade50],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Center(
              child: SizedBox(
                width: 25,
                height: 25,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation(Colors.orange),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Đang chuyển danh mục...",
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Đang tải sản phẩm cho danh mục mới",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandSection(BuildContext context) {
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
      padding: const EdgeInsets.all(16),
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
