import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/environment/environment.dart';
import 'package:vnb_ban_hang/features/payment/data/models/geocoding.model.dart';

class GeocodingService {
  final BaseApiServices _apiServices;
  GeocodingService(this._apiServices);

  Future<List<GeocodingModel>?> getProvinces() async {
    try {
      final response = await _apiServices.getApiResponse(
        '${Environment.apiBaseURL}/geocoding/province',
      );
      // Nếu response là Map, lấy ra danh sách provinces
      print(
        "🚀 ~ GeocodingService ~ getProvinces ~ response: ${response['province']}",
      );
      if (response is Map<String, dynamic> &&
          response.containsKey('province')) {
        return (response['province'] as List)
            .map((item) => GeocodingModel.fromJson(item))
            .toList();
      }
      // Nếu response là List, xử lý như cũ
      if (response is List) {
        return response.map((item) => GeocodingModel.fromJson(item)).toList();
      }
      throw Exception('Invalid provinces response format');
    } catch (e) {
      throw Exception('Failed to fetch provinces: $e');
    }
  }

  Future<List<GeocodingModel>?> getDistricts(String? provinceId) async {
    try {
      String url = '${Environment.apiBaseURL}/geocoding/district';
      if (provinceId?.isNotEmpty == true) {
        url += '?province_id=$provinceId';
      }
      final response = await _apiServices.getApiResponse(url);
      // Nếu response là Map, lấy ra danh sách districts
      if (response is Map<String, dynamic> &&
          response.containsKey('district')) {
        return (response['district'] as List)
            .map((item) => GeocodingModel.fromJson(item))
            .toList();
      }
      // Nếu response là List, xử lý như cũ
      if (response is List) {
        return response.map((item) => GeocodingModel.fromJson(item)).toList();
      }
      throw Exception('Invalid districts response format');
    } catch (e) {
      throw Exception('Failed to fetch districts: $e');
    }
  }

  Future<List<GeocodingModel>?> getWards(String? districtId) async {
    try {
      String url = '${Environment.apiBaseURL}/geocoding/ward';
      if (districtId?.isNotEmpty == true) {
        url += '?district_id=$districtId';
      }
      final response = await _apiServices.getApiResponse(url);
      // Nếu response là Map, lấy ra danh sách wards
      if (response is Map<String, dynamic> && response.containsKey('ward')) {
        return (response['ward'] as List)
            .map((item) => GeocodingModel.fromJson(item))
            .toList();
      }
      // Nếu response là List, xử lý như cũ
      if (response is List) {
        return response.map((item) => GeocodingModel.fromJson(item)).toList();
      }
      throw Exception('Invalid wards response format');
    } catch (e) {
      throw Exception('Failed to fetch wards: $e');
    }
  }

  void dispose() {
    try {
      // Clean up any cached data or resources
      print('GeocodingService disposed successfully');
    } catch (e) {
      print('Error disposing GeocodingService: $e');
    }
  }
}
