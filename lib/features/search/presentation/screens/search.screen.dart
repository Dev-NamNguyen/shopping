import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/search/presentation/screens/search_results_screen.dart';
import 'package:vnb_ban_hang/features/search/presentation/view_model/search.viewmodel.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchSuggestions = false;
  Timer? _debounceTimer; // Timer cho debouncing
  bool _isDebouncing = false; // Track debounce state
  static const Duration _debounceDuration = Duration(
    seconds: 2,
  ); // 2 giây delay

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _searchFocusNode.addListener(_onFocusChanged);

    // Initialize SearchViewModel
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final searchViewModel = context.read<SearchViewModel>();
      searchViewModel.initialize();
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel(); // Cancel timer khi dispose
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    String query = _searchController.text;
    final searchViewModel = context.read<SearchViewModel>();

    // Cancel previous timer
    _debounceTimer?.cancel();

    if (query.isEmpty) {
      setState(() {
        _showSearchSuggestions = false;
        _isDebouncing = false;
      });
      searchViewModel.clearSearchSuggestions();
    } else {
      // Show suggestions immediately when typing
      setState(() {
        _showSearchSuggestions = _searchFocusNode.hasFocus;
        _isDebouncing = true; // Start debouncing
      });

      // Set new timer for API call with 2 seconds delay
      _debounceTimer = Timer(_debounceDuration, () {
        if (mounted && query == _searchController.text) {
          // Only call API if component is still mounted and query hasn't changed
          searchViewModel.getSearchSuggestions(query: query);
          print('🔍 API call after 2s delay: $query');

          if (mounted) {
            setState(() {
              _isDebouncing = false; // Stop debouncing
            });
          }
        }
      });
    }
  }

  void _onFocusChanged() {
    if (_searchFocusNode.hasFocus && _searchController.text.isNotEmpty) {
      _onSearchChanged();
    } else {
      setState(() {
        _showSearchSuggestions = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;

    return Scaffold(
      body: SafeArea(
        child: Consumer<SearchViewModel>(
          builder: (context, searchViewModel, child) {
            return GestureDetector(
              onTap: () {
                // Hide suggestions when tapping outside
                if (_showSearchSuggestions) {
                  setState(() {
                    _showSearchSuggestions = false;
                  });
                  _searchFocusNode.unfocus();
                }
              },
              child: Stack(
                children: [
                  Column(
                    children: [
                      // Search Bar Section
                      _buildSearchBar(colors),

                      // Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // History Section
                              if (!_showSearchSuggestions)
                                _buildHistorySection(colors, searchViewModel),

                              if (!_showSearchSuggestions)
                                const SizedBox(height: 32),

                              // Trending Section
                              if (!_showSearchSuggestions)
                                _buildTrendingSection(colors, searchViewModel),

                              if (!_showSearchSuggestions)
                                const SizedBox(height: 32),

                              // Suggested Products Section
                              if (!_showSearchSuggestions)
                                _buildSuggestedProductsSection(
                                  colors,
                                  searchViewModel,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Search Suggestions Overlay
                  if (_showSearchSuggestions)
                    _buildSearchSuggestions(colors, searchViewModel),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchBar(ColorsBase colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          // Back Button
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 18),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          const SizedBox(width: 12),

          // Search TextField
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm sản phẩm',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    // Perform immediate search when user submits
                    _performImmediateSearch(value);
                    _performSearch(value);
                  }
                },
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Search Button
          Container(
            decoration: BoxDecoration(
              color: colors.themeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () {
                if (_searchController.text.isNotEmpty) {
                  // Perform immediate search when search button is pressed
                  _performImmediateSearch(_searchController.text);
                  _performSearch(_searchController.text);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(
    ColorsBase colors,
    SearchViewModel searchViewModel,
  ) {
    if (searchViewModel.searchHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // History Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'LỊCH SỬ',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                _showClearHistoryDialog(colors, searchViewModel);
              },
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: colors.themeColor,
              ),
              label: Text(
                'Xóa tất cả',
                style: TextStyle(
                  color: colors.themeColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // History Items
        ...searchViewModel.searchHistory.map(
          (item) => _buildHistoryItem(item, colors, searchViewModel),
        ),
      ],
    );
  }

  // Popup xóa tất cả lịch sử - sử dụng màu theme
  void _showClearHistoryDialog(
    ColorsBase colors,
    SearchViewModel searchViewModel,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: colors.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: colors.themeColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline,
                  color: colors.themeColor,
                  size: 28,
                ),
              ),

              const SizedBox(height: 20),

              // Title
              const Text(
                'Xóa tất cả lịch sử?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              // Message
              Text(
                'Tất cả lịch sử tìm kiếm sẽ bị xóa vĩnh viễn',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: const Text(
                        'Hủy',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        searchViewModel.clearSearchHistory();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Đã xóa tất cả lịch sử'),
                            backgroundColor: colors.themeColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.themeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Xóa',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHistoryItem(
    String item,
    ColorsBase colors,
    SearchViewModel searchViewModel,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _performSearch(item),
        child: Row(
          children: [
            // Clock Icon
            Icon(Icons.history, color: Colors.grey.shade600, size: 20),

            const SizedBox(width: 16),

            // Text
            Expanded(
              child: Text(
                item,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
            ),

            // Delete Button
            IconButton(
              icon: const Icon(Icons.close, color: Colors.grey, size: 20),
              onPressed: () {
                _showRemoveItemDialog(item, colors, searchViewModel);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Popup xóa từng item - sử dụng màu theme
  void _showRemoveItemDialog(
    String item,
    ColorsBase colors,
    SearchViewModel searchViewModel,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: colors.backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: colors.themeColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: colors.themeColor, size: 24),
              ),

              const SizedBox(height: 16),

              // Title
              const Text(
                'Xóa khỏi lịch sử',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 8),

              // Message
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                  children: [
                    const TextSpan(text: 'Xóa "'),
                    TextSpan(
                      text: item,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: colors.themeColor,
                      ),
                    ),
                    const TextSpan(text: '" khỏi lịch sử?'),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Hủy',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        searchViewModel.removeFromSearchHistory(item);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Đã xóa "$item"'),
                            backgroundColor: colors.themeColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.themeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Xóa',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendingSection(
    ColorsBase colors,
    SearchViewModel searchViewModel,
  ) {
    if (searchViewModel.trendingKeywords.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Trending Header
        const Text(
          'XU HƯỚNG',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 16),

        // Trending Chips
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: searchViewModel.trendingKeywords
              .map((item) => _buildTrendingChip(item, colors))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildTrendingChip(String item, ColorsBase colors) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.shade200, width: 1),
      ),
      child: InkWell(
        onTap: () => _performSearch(item),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            item,
            style: TextStyle(
              color: colors.themeColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestedProductsSection(
    ColorsBase colors,
    SearchViewModel searchViewModel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CÓ THỂ BẠN SẼ THÍCH',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),

        // Show suggested products if available
        if (searchViewModel.suggestedProducts.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: searchViewModel.suggestedProducts.length,
            itemBuilder: (context, index) {
              final product = searchViewModel.suggestedProducts[index];
              return _buildSuggestedProductItem(product, colors);
            },
          )
        else
          // Loading or empty state
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: searchViewModel.isLoading
                  ? Column(
                      children: [
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.themeColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Đang tải sản phẩm...',
                          style: TextStyle(
                            color: colors.themeColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Không có sản phẩm gợi ý',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
            ),
          ),
      ],
    );
  }

  Widget _buildSuggestedProductItem(ProductModel product, ColorsBase colors) {
    return GestureDetector(
      onTap: () {
        // Navigate to product detail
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
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  color: Colors.grey.shade100,
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                  child: product.imageUrl != null &&
                          product.imageUrl!.isNotEmpty
                      ? Image.network(
                          product.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey.shade400,
                                size: 40,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: Colors.grey.shade200,
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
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
                        )
                      : Container(
                          color: Colors.grey.shade200,
                          child: Icon(
                            Icons.image,
                            color: Colors.grey.shade400,
                            size: 40,
                          ),
                        ),
                ),
              ),
            ),

            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name
                    Text(
                      product.name ?? 'Sản phẩm không có tên',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const Spacer(),

                    // Product Price
                    Text(
                      _formatPrice(product.price ?? 0),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.themeColor,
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

  Widget _buildSearchSuggestions(
    ColorsBase colors,
    SearchViewModel searchViewModel,
  ) {
    return Positioned(
      top: 80, // Position below search bar
      left: 0,
      right: 0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Search Suggestions Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.themeColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: colors.themeColor, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Sản phẩm gợi ý',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colors.themeColor,
                    ),
                  ),
                ],
              ),
            ),

            // Product Suggestions List
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              child: _isDebouncing
                  ? // Debouncing loading indicator
                  Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          SizedBox(
                            width: 32,
                            height: 32,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colors.themeColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Đang tìm kiếm...',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Vui lòng chờ 2 giây',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : searchViewModel.searchSuggestions.isEmpty
                      ? // No results message
                      Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off,
                                color: Colors.grey.shade400,
                                size: 48,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Không có kết quả',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Thử tìm kiếm với từ khóa khác',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        )
                      : // Product suggestions list
                      ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: searchViewModel.searchSuggestions.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            color: Colors.grey.shade200,
                            indent: 16,
                            endIndent: 16,
                          ),
                          itemBuilder: (context, index) {
                            final product =
                                searchViewModel.searchSuggestions[index];
                            return _buildProductSuggestionItem(product, colors);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductSuggestionItem(ProductModel product, ColorsBase colors) {
    return InkWell(
      onTap: () {
        // Navigate to product detail
        Navigator.pushNamed(
          context,
          RouteNames.productDetail,
          arguments: {'id': Uri.parse(product.link!).pathSegments.last},
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Product Image
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade100,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                    ? Image.network(
                        product.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade200,
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey.shade400,
                              size: 30,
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
                      )
                    : Container(
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.image,
                          color: Colors.grey.shade400,
                          size: 30,
                        ),
                      ),
              ),
            ),

            const SizedBox(width: 12),

            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name ?? 'Sản phẩm không có tên',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Product Price
                  Text(
                    _formatPrice(product.price ?? 0),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.themeColor,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow Icon
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey.shade400,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    if (price == 0) return 'Liên hệ';

    // Format number with thousand separators
    String priceStr = price.toStringAsFixed(0);

    // Add thousand separators
    String formattedPrice = '';
    int digitCount = 0;

    for (int i = priceStr.length - 1; i >= 0; i--) {
      if (digitCount > 0 && digitCount % 3 == 0) {
        formattedPrice = '.$formattedPrice';
      }
      formattedPrice = priceStr[i] + formattedPrice;
      digitCount++;
    }

    return '${formattedPrice}đ';
  }

  void _performSearch(String query) {
    final searchViewModel = context.read<SearchViewModel>();

    // Hide suggestions
    setState(() {
      _showSearchSuggestions = false;
    });

    // Remove focus from search field
    _searchFocusNode.unfocus();

    // Add to search history - BẬT LẠI DÒNG NÀY
    searchViewModel.addToSearchHistory(query);

    // Navigate to search results screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchResultsScreen(searchQuery: query),
      ),
    );

    print('Đang tìm kiếm: $query');
    print('Đã thêm vào lịch sử: $query');
  } // Helper method to perform immediate search (no debouncing)

  void _performImmediateSearch(String query) {
    _debounceTimer?.cancel(); // Cancel any pending debounced call

    if (query.isNotEmpty) {
      setState(() {
        _isDebouncing = false; // Stop debouncing
      });

      final searchViewModel = context.read<SearchViewModel>();
      searchViewModel.getSearchSuggestions(query: query);
      print('🚀 Immediate API call: $query');
    }
  }
}
