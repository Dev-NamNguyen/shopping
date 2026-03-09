import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/features/product/data/repositories/product.repository.dart';
import 'package:vnb_ban_hang/features/product/data/services/product.service.dart';
import 'package:vnb_ban_hang/features/product/domain/repositories/product.repository.dart';
import 'package:vnb_ban_hang/features/product/domain/usecases/prodduct.usecase.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product_detail.viewmodel.dart';

class ProductProvider {
  static List<dynamic> productProviders = [
    Provider<ProductService>(
      create: (context) => ProductService(context.read<BaseApiServices>()),
      dispose: (context, service) => service.dispose(),
    ),
    Provider<ProductRepository>(
      create: (context) =>
          ProductRepositoryImpl(productService: context.read<ProductService>()),
    ),
    Provider<ProductUseCase>(
      create: (context) =>
          ProductUseCase(productRepository: context.read<ProductRepository>()),
    ),
    ChangeNotifierProvider<ProductViewModel>(
      create: (context) =>
          ProductViewModel(productUseCase: context.read<ProductUseCase>()),
    ),
    ChangeNotifierProvider<ProductDetailViewModel>(
      create: (context) =>
          ProductDetailViewModel(context.read<ProductUseCase>()),
    ),
  ];
}
