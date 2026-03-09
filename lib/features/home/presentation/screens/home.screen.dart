import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/core/widgets/organisms/brand_section.dart';
import 'package:vnb_ban_hang/core/widgets/organisms/custom_search_bar.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/search/presentation/screens/search.screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ProductViewModel _productViewModel;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isSearchBarVisible = ValueNotifier(
    true,
  ); // Use ValueNotifier

  @override
  void initState() {
    super.initState();

    // Setup scroll listener for pagination and search bar visibility
    _scrollController.addListener(() {
      // Check search bar visibility
      _checkSearchBarVisibility();

      // Pagination logic
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 1000 &&
          mounted) {
        // Use loadMoreProducts method from ViewModel
        _productViewModel.loadMoreProducts();
      }
    });
  }

  void _checkSearchBarVisibility() {
    // Search bar height + padding = approximately 80px
    // Add some buffer to make the transition smoother
    const searchBarHeight = 60.0; // Reduced for smoother transition
    final isVisible = _scrollController.offset < searchBarHeight;

    if (isVisible != _isSearchBarVisible.value && mounted) {
      _isSearchBarVisible.value = isVisible; // Update ValueNotifier
    }
  }

  void _onSearchPressed() {
    // If search bar is not visible, scroll to top to show it
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _productViewModel = context.read<ProductViewModel>();

    // Initialize data only once
    if (!_productViewModel.isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _productViewModel.initialize();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _isSearchBarVisible.dispose(); // Dispose ValueNotifier
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: false,
        backgroundColor: colors.backgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(width: 8),
            Text(
              'Shop',
              style: TextStyle(
                color: colors.themeColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(width: 8),
            SvgPicture.network(
              ConstantsApp.logoUrl,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
            const SizedBox(width: 8),
          ],
        ),
        actions: [
          // Search icon appears with animation when search bar is scrolled out of view
          ValueListenableBuilder<bool>(
            valueListenable: _isSearchBarVisible,
            builder: (context, isVisible, child) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: !isVisible
                    ? IconButton(
                        key: const ValueKey('search_icon'),
                        icon: Icon(Icons.search, color: colors.themeColor),
                        onPressed: _onSearchPressed,
                      )
                    : const SizedBox.shrink(key: ValueKey('empty')),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.shopping_cart_outlined, color: colors.themeColor),
            onPressed: () {
              // Handle cart navigation
            },
          ),
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: colors.themeColor),
            onPressed: () {
              // Handle notification navigation
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                // Search Bar (now inside scroll)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: SimpleSearchDisplay(
                    hintText: 'Tìm kiếm sản phẩm...',
                    onPressed: _onSearchPressed,
                  ),
                ),

                // Banner and other content
                const Banner(),
                _body(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [BrandSection(), SizedBox(height: 10.0), ProductsCollection()],
    );
  }
}

class ProductsCollection extends StatelessWidget {
  const ProductsCollection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Dành Cho Bạn".toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.red.shade600,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 16),
        // Product grid with real data
        Consumer<ProductViewModel>(
          builder: (context, productViewModel, child) {
            return _gridView(productViewModel);
          },
        ),
      ],
    );
  }

  Widget _gridView(ProductViewModel productViewModel) {
    final products = productViewModel.displayedProducts;

    if (productViewModel.isLoading && products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Không có sản phẩm nào',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      children: [
        MasonryGridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 16,
          itemCount: products.length,
          itemBuilder: (ctx, idx) =>
              NewCollectionProductItem(product: products[idx]),
        ),
        // Load more button
        if (productViewModel.hasMore && !productViewModel.isLoadingMore)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => productViewModel.loadMoreProducts(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Xem thêm sản phẩm',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        // Loading more indicator
        if (productViewModel.isLoadingMore)
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

class NewCollectionProductItem extends StatelessWidget {
  final ProductModel product;

  const NewCollectionProductItem({super.key, required this.product});

  String _formatPrice(double? price) {
    if (price == null) return 'N/A';

    // Handle large numbers with K, M notation for better UI
    if (price >= 1000000) {
      return 'Rp${(price / 1000000).toStringAsFixed(1)}M';
    } else if (price >= 1000) {
      return 'Rp${(price / 1000).toStringAsFixed(0)}K';
    } else {
      return 'Rp${price.toStringAsFixed(0)}';
    }
  }

  String _getCategoryFromName(String? name) {
    if (name == null) return 'Product';
    // Simple category extraction based on product name
    String lowerName = name.toLowerCase();
    if (lowerName.contains('áo') ||
        lowerName.contains('shirt') ||
        lowerName.contains('legging')) {
      return 'Apparel';
    } else if (lowerName.contains('giày') || lowerName.contains('shoe')) {
      return 'Footwear';
    } else if (lowerName.contains('vợt') || lowerName.contains('racket')) {
      return 'Racket';
    } else if (lowerName.contains('bóng') || lowerName.contains('ball')) {
      return 'Ball';
    }
    return 'Sports';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          RouteNames.productDetail,
          arguments: {'id': Uri.parse(product.link!).pathSegments.last},
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200, width: 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product.imageUrl ??
                      'https://cdn.shopvnb.com/img/300x300/uploads/danh_muc/air-legging-sport-7_1695720348.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade100,
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey.shade400,
                          size: 40,
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey.shade100,
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.themeColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Product Info
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name ?? 'Unnamed Product',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Category
                  Text(
                    _getCategoryFromName(product.name),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  // Price
                  Row(
                    children: [
                      if (product.discount != null &&
                          product.discount! > 0) ...[
                        Flexible(
                          child: Text(
                            convertValueToVND(product.price),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                              decoration: TextDecoration.lineThrough,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            convertValueToVND(
                              product.price! * (100 - product.discount!) / 100,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.themeColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else
                        Expanded(
                          child: Text(
                            convertValueToVND(product.price),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colors.themeColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
    );
  }
}

class Banner extends StatefulWidget {
  const Banner({super.key});

  @override
  State<Banner> createState() => _BannerState();
}

class _BannerState extends State<Banner> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final List<String> bannerImages = [
      "https://cdn.shopvnb.com/img/1920x640/uploads/slider/65z3ltd-launch-website_1695177820.webp",
      "https://cdn.shopvnb.com/img/768x0/uploads/slider/ynx-eclp-banner_1695178004.webp",
      "https://cdn.shopvnb.com/img/768x0/uploads/slider/1000z-launch-website-banner_1695177885.webp",
      "https://cdn.shopvnb.com/img/1920x640/uploads/slider/thiet-ke-chua-co-ten-12_1727137763.webp",
    ];

    return Column(
      children: [
        CarouselSlider(
          carouselController: _carouselController,
          items: bannerImages.map((imageUrl) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey.shade300,
                      child: const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey,
                          size: 30,
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey.shade200,
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.themeColor,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }).toList(),
          options: CarouselOptions(
            height: 80.0,
            enlargeCenterPage: true,
            autoPlay: true,
            aspectRatio: 2.5,
            autoPlayCurve: Curves.fastOutSlowIn,
            enableInfiniteScroll: true,
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayInterval: const Duration(seconds: 3),
            viewportFraction: 1,
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
        ),

        const SizedBox(height: 16),

        // Indicator dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: bannerImages.asMap().entries.map((entry) {
            return GestureDetector(
              onTap: () => _carouselController.animateToPage(entry.key),
              child: Container(
                width: _currentIndex == entry.key ? 60 : 8,
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: _currentIndex == entry.key
                      ? colors.themeColor
                      : Colors.grey.shade300,
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),
      ],
    );
  }
}
