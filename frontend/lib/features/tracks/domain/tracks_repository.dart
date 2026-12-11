import 'tracks_page_data.dart';

/// Fonte dos dados da página Trilhas (só leitura).
abstract interface class TracksRepository {
  Future<TracksPageData> load();
}
