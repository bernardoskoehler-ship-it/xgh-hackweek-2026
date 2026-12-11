import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../domain/track_enroller.dart';
import '../domain/tracks_page_data.dart';
import '../domain/tracks_repository.dart';
import '../domain/tracks_summary_calculator.dart';

/// Resultado de iniciar/avançar: [completed] = a trilha chegou a 100%;
/// [error] = mensagem amigável se deu errado.
typedef TrackActionResult = ({bool completed, String? error});

/// Estado da página Trilhas: carregamento, filtro, busca e a trilha em
/// andamento. Depende só das abstrações injetadas.
class TracksController extends ChangeNotifier {
  TracksController({
    required this._repository,
    required this._enroller,
    this._calculator = const TracksSummaryCalculator(),
  });

  final TracksRepository _repository;
  final TrackEnroller _enroller;
  final TracksSummaryCalculator _calculator;

  ViewStatus _status = ViewStatus.initial;
  TracksPageData? _data;
  TracksSummary? _summary;
  String? _errorMessage;
  TrackFilter _filter = TrackFilter.all;
  String _query = '';
  String? _busyTrackId;
  bool _disposed = false;

  ViewStatus get status => _status;
  TracksPageData? get data => _data;
  TracksSummary? get summary => _summary;
  String? get errorMessage => _errorMessage;
  TrackFilter get filter => _filter;
  String get query => _query;

  /// Trilha com chamada em andamento (botão com isLoading).
  String? get busyTrackId => _busyTrackId;

  /// Trilhas que passam no filtro e na busca.
  List<TrackItem> get visibleTracks => [
        for (final t in _data?.tracks ?? const <TrackItem>[])
          if (_filter.matches(t) && t.matches(_query)) t,
      ];

  Future<void> load() async {
    _status = ViewStatus.loading;
    _notify();
    try {
      _apply(await _repository.load());
      _status = ViewStatus.success;
    } catch (error) {
      _errorMessage = friendlyErrorMessage(error);
      _status = ViewStatus.error;
    }
    _notify();
  }

  void selectFilter(TrackFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    _notify();
  }

  void search(String query) {
    _query = query;
    _notify();
  }

  Future<TrackActionResult> start(String trackId) => _run(trackId, () => _enroller.start(trackId));

  Future<TrackActionResult> advance(String trackId) => _run(trackId, () => _enroller.advance(trackId));

  // Chama a API, recarrega os dados e diz se a trilha foi concluída agora
  Future<TrackActionResult> _run(String trackId, Future<void> Function() action) async {
    if (_busyTrackId != null) return (completed: false, error: null);
    _busyTrackId = trackId;
    _notify();
    try {
      await action();
      await _refresh();
      final track = _data?.tracks.where((t) => t.id == trackId).firstOrNull;
      return (completed: track?.isCompleted ?? false, error: null);
    } catch (error) {
      return (completed: false, error: friendlyErrorMessage(error));
    } finally {
      _busyTrackId = null;
      _notify();
    }
  }

  // Recarrega sem esqueleto; se falhar, mantém o que já está na tela
  Future<void> _refresh() async {
    try {
      _apply(await _repository.load());
    } catch (_) {}
  }

  void _apply(TracksPageData data) {
    _data = data;
    _summary = _calculator.calculate(data);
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
