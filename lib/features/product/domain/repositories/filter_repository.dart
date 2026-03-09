import 'package:vnb_ban_hang/features/product/data/models/filter.model.dart';
import 'package:vnb_ban_hang/features/product/data/repositories/filter_repository.dart';
import 'package:vnb_ban_hang/features/product/data/services/filter_service.dart';

class FilterRepository implements IFilterRepository {
  final FilterService service;
  FilterRepository(this.service);

  @override
  Future<FilterResponseModel> getFilters(String category) {
    return service.fetchFilters(category);
  }
}
