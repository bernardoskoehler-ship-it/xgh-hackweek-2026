import '../../../core/network/api_client.dart';
import '../domain/hierarchy_data.dart';
import '../domain/hierarchy_repository.dart';

/// Hierarquia via [ApiClient]: GET /hierarchy convertido em [HierarchyData].
class ApiHierarchyRepository implements HierarchyRepository {
  const ApiHierarchyRepository(this._api);

  final ApiClient _api;

  @override
  Future<HierarchyData> load() async {
    final response = await _api.get('/hierarchy');
    return HierarchyData.fromJson(response.requireData<Map<String, dynamic>>());
  }
}
