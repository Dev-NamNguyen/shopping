import 'package:vnb_ban_hang/features/payment/data/models/geocoding.model.dart';

abstract class IGeocodingRepository {
  Future<List<GeocodingModel>?> getProvinces();
  Future<List<GeocodingModel>?> getDistricts(String? provinceId);
  Future<List<GeocodingModel>?> getWards(String? districtId);
}
