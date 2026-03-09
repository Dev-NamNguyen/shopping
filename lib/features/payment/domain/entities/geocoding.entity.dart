import 'package:vnb_ban_hang/features/payment/data/models/geocoding.model.dart';

class GeocodingEntity {
  List<GeocodingModel>? provinces;
  List<GeocodingModel>? districts;
  List<GeocodingModel>? wards;

  GeocodingEntity({this.provinces, this.districts, this.wards});
}
