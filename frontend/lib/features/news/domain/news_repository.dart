import 'news_page_data.dart';

/// Leitura do mural (notícias, eventos e aniversariantes).
abstract interface class NewsRepository {
  /// Lança ApiException em caso de falha.
  Future<NewsPageData> load();
}
