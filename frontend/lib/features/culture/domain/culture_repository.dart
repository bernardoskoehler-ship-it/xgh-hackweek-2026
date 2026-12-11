import 'culture_data.dart';

/// Fonte dos dados da página Cultura e onboarding (mock, API real...).
abstract interface class CultureRepository {
  /// Carrega a página. Lança ApiException em caso de falha.
  Future<CultureData> load();
}
