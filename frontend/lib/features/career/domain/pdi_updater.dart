import 'pdi_goal.dart';
import 'pdi_status.dart';

/// Altera o status de uma meta do PDI e devolve a meta atualizada.
abstract interface class PdiUpdater {
  Future<PdiGoal> updateStatus(String goalId, PdiStatus status);
}
