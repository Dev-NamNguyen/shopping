import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/features/product/data/services/product.service.dart';
import 'package:vnb_ban_hang/features/search/data/repositories/search.repository.dart';
import 'package:vnb_ban_hang/features/search/data/services/search.service.dart';
import 'package:vnb_ban_hang/features/search/domain/repositories/search.repository.dart';
import 'package:vnb_ban_hang/features/search/domain/usecases/search.usecase.dart';
import 'package:vnb_ban_hang/features/search/presentation/view_model/search.viewmodel.dart';

class SearchProvider {
  static List<dynamic> searchProviders = [
    Provider<ProductService>(
      create: (context) => ProductService(context.read<BaseApiServices>()),
    ),
    Provider<SearchService>(
      create: (context) => SearchService(context.read<ProductService>()),
      // dispose: (context, service) => service.dispose(),
    ),
    Provider<SearchRepository>(
      create: (context) =>
          SearchRepositoryImpl(searchService: context.read<SearchService>()),
    ),
    Provider<SearchUseCase>(
      create: (context) =>
          SearchUseCase(searchRepository: context.read<SearchRepository>()),
    ),
    ChangeNotifierProvider<SearchViewModel>(
      create: (context) =>
          SearchViewModel(searchUseCase: context.read<SearchUseCase>()),
    ),
  ];
}
