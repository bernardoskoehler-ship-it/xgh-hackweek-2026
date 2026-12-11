import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../domain/career_page_data.dart';
import '../domain/career_repository.dart';
import '../domain/pdi_updater.dart';

/// Estado da página PDI: carregamento e alteração do status das metas.
/// Depende só das abstrações injetadas.
class CareerController extends ChangeNotifier {
  CareerController({required this._repository, required this._pdiUpdater});

  final CareerRepository _repository;
  final PdiUpdater _pdiUpdater;

  ViewStatus _status = ViewStatus.initial;
  CareerPageData? _data;
  String? _errorMessage;
  String? _savingGoalId;
  bool _disposed = false;

  ViewStatus get status => _status;
  CareerPageData? get data => _data;
  String? get errorMessage => _errorMessage;

  /// Meta sendo salva (botão "Salvar" com isLoading).
  String? get savingGoalId => _savingGoalId;

  Future<void> load() async {
    _status = ViewStatus.loading;
    _notify();
    try {
      _data = await _repository.load();
      _status = ViewStatus.success;
    } catch (error) {
      _errorMessage = friendlyErrorMessage(error);
      _status = ViewStatus.error;
    }
    _notify();
  }

  /// Salva o status da meta. Devolve null se deu certo, ou a mensagem de erro.
  Future<String?> updateGoal(String goalId, PdiStatus status) async {
    if (_savingGoalId != null || _data == null) return null;
    _savingGoalId = goalId;
    _notify();
    try {
      final goal = await _pdiUpdater.updateStatus(goalId, status);
      _data = _data!.withGoal(goal);
      return null;
    } catch (error) {
      return friendlyErrorMessage(error);
    } finally {
      _savingGoalId = null;
      _notify();
    }
  }

  // Evita notificar depois que a página foi fechada
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
