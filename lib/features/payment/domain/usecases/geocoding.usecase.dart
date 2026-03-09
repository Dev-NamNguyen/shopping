import 'package:vnb_ban_hang/features/payment/data/models/geocoding.model.dart';
import 'package:vnb_ban_hang/features/payment/domain/repositories/geocoding.repository.dart';

class GeocodingUseCase {
  final IGeocodingRepository _geocodingRepository;
  GeocodingUseCase(this._geocodingRepository);

  Future<List<GeocodingModel>?> getProvinces() async {
    final data = await _geocodingRepository.getProvinces();
    print('Fetching provinces... ${data?.length ?? 0}');
    return data;
  }

  Future<List<GeocodingModel>?> getDistricts(String? provinceId) async {
    return await _geocodingRepository.getDistricts(provinceId);
  }

  Future<List<GeocodingModel>?> getWards(String? districtId) async {
    return await _geocodingRepository.getWards(districtId);
  }
}
