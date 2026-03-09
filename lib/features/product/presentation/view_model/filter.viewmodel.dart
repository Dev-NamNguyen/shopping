import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/product/data/models/filter.model.dart';
import 'package:vnb_ban_hang/features/product/domain/usecases/get_filters.usecase.dart';

class FilterViewModel with ChangeNotifier {
  final GetFiltersUseCase getFiltersUseCase;

  FilterViewModel({required this.getFiltersUseCase});

  // Filter state
  FilterResponseModel? _filters;
  FilterResponseModel? get filters => _filters;
  bool _isLoadingFilters = false;
  bool get isLoadingFilters => _isLoadingFilters;
  String? _filtersError;
  String? get filtersError => _filtersError;

  // Lưu filter đã chọn
  Map<String, List<String>> _selectedFilters = {};
  Map<String, List<String>> get selectedFilters => _selectedFilters;

  void setSelectedFilters(Map<String, List<String>> filters) {
    _selectedFilters = Map<String, List<String>>.from(filters);
    notifyListeners();
  }

  void clearSelectedFilters(bool isMount) {
    _selectedFilters.clear();

    if (!isMount) return;
    notifyListeners();
  }

  Future<void> fetchFilters(String category) async {
    _isLoadingFilters = true;
    _filtersError = null;
    notifyListeners();
    try {
      final result = await getFiltersUseCase.call(category);
      _filters = result;
    } catch (e) {
      _filtersError = e.toString();
      _filters = null;
    } finally {
      _isLoadingFilters = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    try {
      // Clear cached data
      _filters = null;
      _selectedFilters.clear();
      _filtersError = null;

      print('FilterViewModel disposed successfully');
    } catch (e) {
      print('Error disposing FilterViewModel: $e');
    } finally {
      super.dispose();
    }
  }
}
