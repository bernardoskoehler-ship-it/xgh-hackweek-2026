import 'home_summary.dart';

/// Fonte dos dados da Home. Implementações (mock, API...) são intercambiáveis.
abstract interface class HomeRepository {
  /// Carrega o resumo da Home. Lança ApiException em caso de falha.
  Future<HomeSummary> load();
}
