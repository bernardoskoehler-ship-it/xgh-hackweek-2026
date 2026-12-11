import '../../../core/network/api_client.dart';
import '../domain/mood_repository.dart';

/// Humor via [ApiClient]: POST /mood.
class ApiMoodRepository implements MoodRepository {
  const ApiMoodRepository(this._api);

  final ApiClient _api;

  @override
  Future<void> register(String mood) async {
    final response = await _api.post('/mood', body: {'mood': mood});
    response.ensureSuccess();
  }
}
