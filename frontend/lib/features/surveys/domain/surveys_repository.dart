import 'surveys_page_data.dart';

/// Leitura da página e resposta das pesquisas.
abstract interface class SurveysRepository {
  /// Lança ApiException em caso de falha.
  Future<SurveysPageData> load();

  /// Envia a nota (1 a escala) da pesquisa [id].
  Future<void> answerSurvey(String id, int score);
}
