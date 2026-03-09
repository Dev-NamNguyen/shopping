import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/brand_product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_detail.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_rating.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/usecases/prodduct.usecase.dart';

class ProductViewModel with ChangeNotifier {
  final ProductUseCase productUseCase;

  // Original properties
  ProductEntity _product = ProductEntity(products: []);
  ProductEntity get product => _product;
  ProductEntity _brandProduct = ProductEntity(products: []);
  ProductEntity get brandProduct => _brandProduct;
  ProductDetailEntity _productDetail = ProductDetailEntity(productDetail: null);
  ProductDetailEntity get productDetail => _productDetail;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // New pagination properties
  List<ProductModel> _allProducts = [];
  final List<ProductModel> _displayedProducts = [];
  List<ProductModel> get displayedProducts => _displayedProducts;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  int _currentPage = 1;
  final int _pageSize = 40;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  String _selectedCategory = "all";
  String get selectedCategory => _selectedCategory;

  ProductViewModel({required this.productUseCase});

  void setLoading(bool value, {CallbackAction? action}) {
    if (_isLoading != value) {
      // Only notify if value actually changes
      _isLoading = value;
      print('setLoading: $_isLoading');
      notifyListeners();
    }
  }

  void _setLoadingMore(bool value) {
    if (_isLoadingMore != value) {
      // Only notify if value actually changes
      _isLoadingMore = value;
      print('setLoadingMore: $_isLoadingMore');
      notifyListeners();
    }
  }

  Future<void> initialize() async {
    if (_isInitialized) {
      print('ProductViewModel already initialized, skipping...');
      return;
    }

    print('Initializing ProductViewModel...');
    setLoading(true);
    try {
      await loadProducts();
      _allProducts = _product.products.toList()..shuffle();
      _resetPagination();
      await _loadNextPage();
      _isInitialized = true;
      print('ProductViewModel initialized successfully');
    } catch (e) {
      print('Error initializing: $e');
    } finally {
      setLoading(false);
    }
  }

  Future<void> selectCategory(String category) async {
    if (_selectedCategory == category || _isLoading) return;

    _selectedCategory = category;
    _resetPagination();
    setLoading(true);

    try {
      if (category == 'all') {
        final products = await fetchProducts();
        _allProducts = products.products;
      } else {
        final products = await fetchTypeProducts(type: category);
        _allProducts = products.products;
      }

      await _loadNextPage();
    } catch (e) {
      print('Error selecting category: $e');
    } finally {
      setLoading(false);
    }
  }

  Future<void> loadMoreProducts() async {
    // Add multiple protection checks
    if (!_hasMore || _isLoadingMore || _isLoading) {
      print(
        'Skipping loadMoreProducts: hasMore=$_hasMore, isLoadingMore=$_isLoadingMore, isLoading=$_isLoading',
      );
      return;
    }

    print('Loading more products - Current page: $_currentPage');
    await _loadNextPage();
  }

  Future<void> _loadNextPage() async {
    if (!_hasMore || _isLoadingMore) {
      print(
        'Skipping _loadNextPage: hasMore=$_hasMore, isLoadingMore=$_isLoadingMore',
      );
      return;
    }

    print('_loadNextPage called - Setting loading more to true');
    print(
      'Total products: ${_allProducts.length}, Current displayed: ${_displayedProducts.length}, Current page: $_currentPage',
    );
    _setLoadingMore(true);

    try {
      // Simulate loading delay
      await Future.delayed(const Duration(milliseconds: 500));

      final nextItems = _allProducts
          .skip((_currentPage - 1) * _pageSize)
          .take(_pageSize)
          .toList();

      print('Loading page $_currentPage with ${nextItems.length} items');
      print('Skip: ${(_currentPage - 1) * _pageSize}, Take: $_pageSize');

      if (nextItems.isEmpty) {
        _hasMore = false;
        print('No more items available');
      } else {
        _displayedProducts.addAll(nextItems);
        _currentPage++;
        print(
          'Added ${nextItems.length} items. New displayed count: ${_displayedProducts.length}',
        );
        if (nextItems.length < _pageSize) {
          _hasMore = false;
          print(
            'Last page reached - items returned (${nextItems.length}) < page size ($_pageSize)',
          );
        }
      }
    } catch (e) {
      print('Error loading next page: $e');
    } finally {
      print('_loadNextPage completed - Setting loading more to false');
      print(
        'Final state: hasMore=$_hasMore, displayed=${_displayedProducts.length}, total=${_allProducts.length}',
      );
      _setLoadingMore(false);
    }
  }

  void _resetPagination() {
    _displayedProducts.clear();
    _currentPage = 1;
    _hasMore = true;
    _isLoadingMore = false;
  }

  // Keep original methods but update them to work with new pagination
  Future<void> loadProducts() async {
    print('loadProducts() called');
    setLoading(true);
    await Future.delayed(const Duration(seconds: 3));
    try {
      _product = await fetchProducts();
      print('Products loaded successfully: ${_product.products.length} items');
      // Remove notifyListeners() here to prevent rebuild loop
      setLoading(false);
    } catch (e) {
      // Handle any errors that occur during the fetch
      print('Error loading products: $e');
      setLoading(false);
    }
  }

  Future<void> loadTypeProducts({String? type, String? brand}) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 3));
    try {
      _product = await fetchTypeProducts(type: type ?? '', brand: brand ?? '');
      setLoading(false);
    } catch (e) {
      // Handle any errors that occur during the fetch
      print('Error loading products: $e');
    }
  }

  Future<void> loadBrandProducts(String branch) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 3));
    try {
      _brandProduct = await fetchBranchProducts(branch);
      setLoading(false);
    } catch (e) {
      // Handle any errors that occur during the fetch
      print('Error loading products: $e');
    }
  }

  Future<BrandProductEntity?> fetchPopularBrandCollection() async {
    return await productUseCase.fetchPopularBrandCollection();
  }

  Future<ProductEntity> fetchProducts() async {
    return await productUseCase.fetchProducts();
  }

  Future<ProductEntity> fetchTypeProducts({
    String type = '',
    String brand = '',
  }) async {
    return await productUseCase.fetchTypeProducts(type: type, brand: brand);
  }

  Future<ProductEntity> fetchBranchProducts(String branch) async {
    return await productUseCase.fetchBrandProducts(branch);
  }

  Future<ProductEntity> fetchSaleProducts() async {
    return await productUseCase.fetchSaleProducts();
  }

  Future<ProductRatingEntity?> fetchProductRating(String idProduct) async {
    return await productUseCase.fetchProductRating(idProduct);
  }

  @override
  void dispose() {
    try {
      // Clear any cached data
      _allProducts.clear();
      _displayedProducts.clear();

      // Reset pagination state
      _currentPage = 1;
      _hasMore = true;
      _isLoading = false;
      _isLoadingMore = false;
      _isInitialized = false;

      print('ProductViewModel disposed successfully');
    } catch (e) {
      print('Error disposing ProductViewModel: $e');
    } finally {
      super.dispose();
    }
  }
}
