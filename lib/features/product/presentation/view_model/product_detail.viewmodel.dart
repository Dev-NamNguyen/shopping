import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_detail.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_rating.entity.dart';
import 'package:vnb_ban_hang/features/product/domain/usecases/prodduct.usecase.dart';

class ProductDetailViewModel with ChangeNotifier {
  final ProductUseCase productUseCase;
  String idProduct = '';
  String get getIdProduct => idProduct;

  ProductDetailEntity? _productDetail;
  ProductDetailEntity? get productDetail => _productDetail;

  ProductRatingEntity? _productRating;
  ProductRatingEntity? get productRating => _productRating;

  ProductDetailViewModel(this.productUseCase);

  void init(String idProduct) {
    this.idProduct = idProduct;
  }

  Future<void> loadProductDetail() async {
    try {
      final productDetail = await productUseCase.fetchProductDetail(
        idProduct: idProduct,
      );
      _productDetail = productDetail;
      notifyListeners();
    } catch (e) {
      print('Error loading product detail: $e');
    }
  }

  Future<void> loadProductRating() async {
    try {
      final productRating = await productUseCase.fetchProductRating(idProduct);
      _productRating = productRating;
      notifyListeners();
    } catch (e) {
      print('Error loading product rating: $e');
    }
  }

  Future<ProductRatingEntity?> fetchProductRating() async {
    return await productUseCase.fetchProductRating(idProduct);
  }

  Future<ProductDetailEntity?> fetchProductDetail() async {
    return await productUseCase.fetchProductDetail(idProduct: idProduct);
  }

  @override
  void dispose() {
    try {
      // Clear cached data
      _productDetail = null;
      _productRating = null;
      idProduct = '';

      print('ProductDetailViewModel disposed successfully');
    } catch (e) {
      print('Error disposing ProductDetailViewModel: $e');
    } finally {
      super.dispose();
    }
  }
}
