import '../../../core/network/api_client.dart';
import '../domain/track_enroller.dart';

/// Inicia e avança trilhas via [ApiClient] (POST /tracks/{id}/start e /advance).
class ApiTrackEnroller implements TrackEnroller {
  const ApiTrackEnroller(this._api);

  final ApiClient _api;

  @override
  Future<void> start(String trackId) => _post(trackId, 'start');

  @override
  Future<void> advance(String trackId) => _post(trackId, 'advance');

  Future<void> _post(String trackId, String action) async {
    final response = await _api.post('/tracks/${Uri.encodeComponent(trackId)}/$action');
    response.ensureSuccess();
  }
}
