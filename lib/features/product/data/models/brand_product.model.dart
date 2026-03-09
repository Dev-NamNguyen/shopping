import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';

class BrandProduct {
  final String brandName;
  final List<ProductModel> products;

  BrandProduct({required this.brandName, required this.products});
}
