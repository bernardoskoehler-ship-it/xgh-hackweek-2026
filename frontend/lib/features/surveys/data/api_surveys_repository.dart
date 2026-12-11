import '../../../core/network/api_client.dart';
import '../domain/surveys_page_data.dart';
import '../domain/surveys_repository.dart';

/// Pesquisas via [ApiClient]: GET /surveys + GET /suggestions e POST da resposta.
class ApiSurveysRepository implements SurveysRepository {
  const ApiSurveysRepository(this._api);

  final ApiClient _api;

  @override
  Future<SurveysPageData> load() async {
    final [surveys, suggestions] = await Future.wait([_api.get('/surveys'), _api.get('/suggestions')]);
    return SurveysPageData.fromJson({
      'surveys': surveys.requireData<Map<String, dynamic>>(),
      'suggestions': suggestions.requireData<Map<String, dynamic>>(),
    });
  }

  @override
  Future<void> answerSurvey(String id, int score) async {
    final response = await _api.post('/surveys/${Uri.encodeComponent(id)}/answer', body: {'score': score});
    response.ensureSuccess();
  }
}
