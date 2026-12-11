import '../../../core/network/api_client.dart';
import '../domain/tracks_page_data.dart';
import '../domain/tracks_repository.dart';

/// Trilhas via [ApiClient]: GET /tracks convertido em modelos.
class ApiTracksRepository implements TracksRepository {
  const ApiTracksRepository(this._api);

  final ApiClient _api;

  @override
  Future<TracksPageData> load() async {
    final response = await _api.get('/tracks');
    return TracksPageData.fromJson(response.requireData<Map<String, dynamic>>());
  }
}
