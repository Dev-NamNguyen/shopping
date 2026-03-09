import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import '../models/filter.model.dart';

class FilterService {
  final BaseApiServices apiServices;

  FilterService(this.apiServices);

  Future<FilterResponseModel> fetchFilters(String category) async {
    // final url = Uri.parse('${ConstantsApp.baseUrl}/filters?category=$category');
    // final response = await http.post(url);
    // if (response.statusCode == 200) {
    //   final data = json.decode(response.body);
    //   return FilterResponseModel.fromJson(data);
    // } else {
    //   throw Exception('Failed to load filters');
    // }
    try {
      return await apiServices
          .getApiResponse('${ConstantsApp.baseUrl}/filters?category=$category')
          .then((response) {
        print("🚀 ~ FilterService ~ fetchFilters ~ response: $response");
        return FilterResponseModel.fromJson(response);
      }).onError((error, stackTrace) {
        throw Exception('Failed to fetch filters: $error');
      });
    } catch (e) {
      throw Exception('Failed to fetch filters: $e');
    }
  }
}
