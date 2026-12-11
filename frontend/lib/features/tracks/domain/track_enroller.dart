/// Inicia e avança trilhas.
abstract interface class TrackEnroller {
  /// Começa a trilha (ela vai para 5%).
  Future<void> start(String trackId);

  /// Conclui o módulo atual (soma um módulo ao progresso).
  Future<void> advance(String trackId);
}
