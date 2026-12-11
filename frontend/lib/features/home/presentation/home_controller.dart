import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../domain/home_repository.dart';
import '../domain/home_summary.dart';
import '../domain/mood_repository.dart';

/// Lógica da Home: carrega o resumo e registra o humor.
/// Depende só das abstrações [HomeRepository] e [MoodRepository].
class HomeController extends ChangeNotifier {
  HomeController({required this._homeRepository, required this._moodRepository});

  final HomeRepository _homeRepository;
  final MoodRepository _moodRepository;

  ViewStatus _status = ViewStatus.initial;
  HomeSummary? _summary;
  String? _selectedMood;
  String? _errorMessage;
  bool _disposed = false;

  ViewStatus get status => _status;
  HomeSummary? get summary => _summary;
  String? get selectedMood => _selectedMood;
  String? get errorMessage => _errorMessage;

  /// Busca o resumo; em caso de erro guarda a mensagem amigável.
  Future<void> load() async {
    _status = ViewStatus.loading;
    _notify();
    try {
      _summary = await _homeRepository.load();
      _status = ViewStatus.success;
    } catch (error) {
      _errorMessage = friendlyErrorMessage(error);
      _status = ViewStatus.error;
    }
    _notify();
  }

  /// Marca o humor na hora e envia à API. Devolve null se deu certo,
  /// ou a mensagem de erro (e desfaz a seleção).
  Future<String?> selectMood(String mood) async {
    final previous = _selectedMood;
    _selectedMood = mood;
    _notify();
    try {
      await _moodRepository.register(mood);
      return null;
    } catch (error) {
      _selectedMood = previous;
      _notify();
      return friendlyErrorMessage(error);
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
