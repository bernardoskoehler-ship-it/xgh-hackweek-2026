import '../../../core/network/api_client.dart';
import '../domain/home_repository.dart';
import '../domain/home_summary.dart';

/// Home via [ApiClient]: GET /home convertido em [HomeSummary].
class ApiHomeRepository implements HomeRepository {
  const ApiHomeRepository(this._api);

  final ApiClient _api;

  @override
  Future<HomeSummary> load() async {
    final response = await _api.get('/home');
    return HomeSummary.fromJson(response.requireData<Map<String, dynamic>>());
  }
}
