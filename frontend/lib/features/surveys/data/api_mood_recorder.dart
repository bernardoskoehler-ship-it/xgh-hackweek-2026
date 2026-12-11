import '../../../core/network/api_client.dart';
import '../domain/mood_option.dart';
import '../domain/mood_recorder.dart';

/// Humor via [ApiClient]: POST /mood com o id da opção.
class ApiMoodRecorder implements MoodRecorder {
  const ApiMoodRecorder(this._api);

  final ApiClient _api;

  @override
  Future<void> record(MoodOption mood) async {
    final response = await _api.post('/mood', body: {'mood': mood.toJson()});
    response.ensureSuccess();
  }
}
