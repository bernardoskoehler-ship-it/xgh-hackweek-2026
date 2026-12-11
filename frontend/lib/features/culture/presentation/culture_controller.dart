import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../domain/culture_data.dart';
import '../domain/culture_repository.dart';

/// Estado da página Cultura: carregamento (loading → success/error) e os
/// passos do guia marcados na tela. Depende só de [CultureRepository].
class CultureController extends ChangeNotifier {
  CultureController(this._repository);

  final CultureRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  CultureData? _data;
  List<OnboardingStep> _steps = const [];
  bool _stepsChanged = false;
  String? _errorMessage;
  bool _disposed = false;

  ViewStatus get status => _status;
  CultureData? get data => _data;
  String? get errorMessage => _errorMessage;

  /// Passos do guia com as marcações feitas na tela.
  List<OnboardingStep> get steps => _steps;

  /// Progresso do onboarding: o valor da API até o primeiro toque num
  /// passo; depois, passos feitos ÷ total de passos.
  double get progress {
    if (!_stepsChanged || _steps.isEmpty) return _data?.progress.value ?? 0;
    return _steps.where((s) => s.done).length / _steps.length;
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    _notify();
    try {
      final data = await _repository.load();
      _data = data;
      _steps = data.guide.steps;
      _stepsChanged = false;
      _status = ViewStatus.success;
    } catch (error) {
      _errorMessage = friendlyErrorMessage(error);
      _status = ViewStatus.error;
    }
    _notify();
  }

  /// Alterna o passo entre feito e pendente (só na tela, não vai para a API).
  void toggleStep(String id) {
    _steps = [for (final s in _steps) s.id == id ? s.copyWith(done: !s.done) : s];
    _stepsChanged = true;
    _notify();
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
