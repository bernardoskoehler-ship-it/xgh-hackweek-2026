import '../../../core/network/api_client.dart';
import '../domain/news_draft.dart';
import '../domain/news_item.dart';
import '../domain/news_publisher.dart';

/// Publicação via [ApiClient]: POST /news.
class ApiNewsPublisher implements NewsPublisher {
  const ApiNewsPublisher(this._api);

  final ApiClient _api;

  @override
  Future<NewsItem> publish(NewsDraft draft) async {
    final response = await _api.post('/news', body: draft.toJson());
    return NewsItem.fromJson(response.requireData<Map<String, dynamic>>());
  }
}
