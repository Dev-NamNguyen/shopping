import 'package:vnb_ban_hang/features/payment/data/models/geocoding.model.dart';
import 'package:vnb_ban_hang/features/payment/data/services/geocoding.service.dart';
import 'package:vnb_ban_hang/features/payment/domain/repositories/geocoding.repository.dart';

class GeocodingRepository implements IGeocodingRepository {
  final GeocodingService _geocodingService;
  GeocodingRepository(this._geocodingService);

  @override
  Future<List<GeocodingModel>?> getDistricts(String? provinceId) {
    return _geocodingService.getDistricts(provinceId);
  }

  @override
  Future<List<GeocodingModel>?> getProvinces() {
    return _geocodingService.getProvinces();
  }

  @override
  Future<List<GeocodingModel>?> getWards(String? districtId) {
    return _geocodingService.getWards(districtId);
  }
}
