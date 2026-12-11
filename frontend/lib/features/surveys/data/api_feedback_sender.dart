import '../../../core/network/api_client.dart';
import '../domain/feedback_draft.dart';
import '../domain/feedback_sender.dart';

/// Sugestões via [ApiClient]: POST /suggestions.
class ApiFeedbackSender implements FeedbackSender {
  const ApiFeedbackSender(this._api);

  final ApiClient _api;

  @override
  Future<void> send(FeedbackDraft draft) async {
    final response = await _api.post('/suggestions', body: draft.toJson());
    response.ensureSuccess();
  }
}
