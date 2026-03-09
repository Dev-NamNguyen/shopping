import '../../data/models/filter.model.dart';
import '../../data/repositories/filter_repository.dart';

class GetFiltersUseCase {
  final IFilterRepository repository;
  GetFiltersUseCase(this.repository);

  Future<FilterResponseModel> call(String category) {
    return repository.getFilters(category);
  }
}
