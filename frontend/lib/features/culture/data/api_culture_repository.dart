import '../../../core/network/api_client.dart';
import '../domain/culture_data.dart';
import '../domain/culture_repository.dart';

/// Cultura via [ApiClient]: GET /culture convertido em [CultureData].
class ApiCultureRepository implements CultureRepository {
  const ApiCultureRepository(this._api);

  final ApiClient _api;

  @override
  Future<CultureData> load() async {
    final response = await _api.get('/culture');
    return CultureData.fromJson(response.requireData<Map<String, dynamic>>());
  }
}
