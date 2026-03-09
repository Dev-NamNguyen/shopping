import '../models/filter.model.dart';

abstract class IFilterRepository {
  Future<FilterResponseModel> getFilters(String category);
}
