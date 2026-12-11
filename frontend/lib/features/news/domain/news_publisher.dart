import 'news_draft.dart';
import 'news_item.dart';

/// Publicação de notícias pelo RH. Separada da leitura (interfaces pequenas).
abstract interface class NewsPublisher {
  /// Devolve a notícia criada. Lança ApiException em caso de falha.
  Future<NewsItem> publish(NewsDraft draft);
}
