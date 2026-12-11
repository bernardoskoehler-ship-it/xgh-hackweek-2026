import '../../../core/network/api_client.dart';
import '../domain/career_page_data.dart';
import '../domain/career_repository.dart';

/// PDI via [ApiClient]: GET /career convertido em modelos.
class ApiCareerRepository implements CareerRepository {
  const ApiCareerRepository(this._api);

  final ApiClient _api;

  @override
  Future<CareerPageData> load() async {
    final response = await _api.get('/career');
    return CareerPageData.fromJson(response.requireData<Map<String, dynamic>>());
  }
}
