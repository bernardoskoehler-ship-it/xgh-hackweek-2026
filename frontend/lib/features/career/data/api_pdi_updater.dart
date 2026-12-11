import '../../../core/network/api_client.dart';
import '../domain/pdi_goal.dart';
import '../domain/pdi_status.dart';
import '../domain/pdi_updater.dart';

/// Status do PDI via [ApiClient]: PUT /career/pdi/{id}.
class ApiPdiUpdater implements PdiUpdater {
  const ApiPdiUpdater(this._api);

  final ApiClient _api;

  @override
  Future<PdiGoal> updateStatus(String goalId, PdiStatus status) async {
    final response = await _api.put('/career/pdi/${Uri.encodeComponent(goalId)}', body: {'status': status.toJson()});
    return PdiGoal.fromJson(response.requireData<Map<String, dynamic>>());
  }
}
