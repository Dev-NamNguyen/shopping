import 'package:vnb_ban_hang/features/product/data/models/variant_product.model.dart';

class InfoProductModel {
  String name;
  String brand;
  String status;
  double price;
  double oldPrice;
  String description;
  String? type;
  String? idProduct;
  List<VariantProductModel>? variantProduct;
  Map<String, String>? specification;
  List<String> images;

  InfoProductModel({
    this.idProduct,
    this.name = "",
    this.brand = "",
    this.status = "",
    this.description = "",
    this.price = 0.0,
    this.oldPrice = 0.0,
    this.variantProduct,
    this.specification,
    this.type,
    this.images = const [],
  });

  @override
  String toString() {
    return 'InfoProductModel(name: $name, brand: $brand, status: $status, price: $price, oldPrice: $oldPrice, description: $description, type: $type, idProduct: $idProduct, variantProduct: $variantProduct, specification: $specification, images: $images)';
  }
}
