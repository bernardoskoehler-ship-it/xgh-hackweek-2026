import '../../../core/network/api_client.dart';
import '../domain/news_page_data.dart';
import '../domain/news_repository.dart';

/// Mural via [ApiClient]: busca as três listas em paralelo e converte.
class ApiNewsRepository implements NewsRepository {
  const ApiNewsRepository(this._api);

  final ApiClient _api;

  @override
  Future<NewsPageData> load() async {
    final [news, events, birthdays] = await Future.wait([
      _api.get('/news'),
      _api.get('/events'),
      _api.get('/birthdays'),
    ]);
    return NewsPageData.fromJson({
      'news': news.requireData<Map<String, dynamic>>(),
      'events': events.requireData<Map<String, dynamic>>(),
      'birthdays': birthdays.requireData<Map<String, dynamic>>(),
    });
  }
}
