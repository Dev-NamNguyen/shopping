import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/payment/data/models/geocoding.model.dart';
import 'package:vnb_ban_hang/features/payment/domain/entities/geocoding.entity.dart';
import 'package:vnb_ban_hang/features/payment/domain/usecases/geocoding.usecase.dart';

class GeocodingViewModel with ChangeNotifier {
  final GeocodingUseCase _geocodingUseCase;
  GeocodingViewModel(this._geocodingUseCase);

  final GeocodingEntity _geocodingEntity = GeocodingEntity(
    provinces: [],
    districts: [],
    wards: [],
  );
  GeocodingEntity get geocodingEntity => _geocodingEntity;

  List<GeocodingModel> filterWardsByDistrict(String? districtId) {
    if (districtId == null || _geocodingEntity.districts == null) {
      return [];
    }
    return _geocodingEntity.wards!
        .where((p) => p.parentCode == districtId)
        .toList();
  }

  List<GeocodingModel> filterDistrictsByProvince(String? provinceId) {
    if (provinceId == null || _geocodingEntity.provinces == null) {
      return [];
    }
    return _geocodingEntity.districts!
        .where((p) => p.parentCode == provinceId)
        .toList();
  }

  Future<void> getProvinces() async {
    try {
      _geocodingEntity.provinces = await _geocodingUseCase.getProvinces();
      print('Fetched provinces: ${_geocodingEntity.provinces?.length ?? 0}');
    } catch (e) {
      print('Error fetching provinces: $e');
    }
    notifyListeners();
  }

  Future<void> getDistricts({String? provinceId}) async {
    try {
      _geocodingEntity.districts = await _geocodingUseCase.getDistricts(
        provinceId,
      );
    } catch (e) {
      print('Error fetching districts: $e');
    }
    notifyListeners();
  }

  Future<void> getWards({String? districtId}) async {
    try {
      _geocodingEntity.wards = await _geocodingUseCase.getWards(districtId);
    } catch (e) {
      print('Error fetching wards: $e');
    }
    notifyListeners();
  }

  @override
  void dispose() {
    try {
      // Clear cached data
      _geocodingEntity.provinces?.clear();
      _geocodingEntity.districts?.clear();
      _geocodingEntity.wards?.clear();

      print('GeocodingViewModel disposed successfully');
    } catch (e) {
      print('Error disposing GeocodingViewModel: $e');
    } finally {
      super.dispose();
    }
  }
}
