import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/features/product/data/repositories/filter_repository.dart';
import 'package:vnb_ban_hang/features/product/data/services/filter_service.dart';
import 'package:vnb_ban_hang/features/product/domain/repositories/filter_repository.dart';
import 'package:vnb_ban_hang/features/product/domain/usecases/get_filters.usecase.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/filter.viewmodel.dart';

class FilterProvider {
  static List<dynamic> filterProviders = [
    Provider<FilterService>(
      create: (context) => FilterService(context.read<BaseApiServices>()),
    ),
    Provider<IFilterRepository>(
      create: (context) => FilterRepository(context.read<FilterService>()),
    ),
    Provider<GetFiltersUseCase>(
      create: (context) => GetFiltersUseCase(context.read<IFilterRepository>()),
    ),
    ChangeNotifierProvider<FilterViewModel>(
      create: (context) =>
          FilterViewModel(getFiltersUseCase: context.read<GetFiltersUseCase>()),
    ),
  ];
}
