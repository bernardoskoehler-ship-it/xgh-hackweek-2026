import 'career_page_data.dart';

/// Fonte dos dados da página PDI (só leitura).
abstract interface class CareerRepository {
  Future<CareerPageData> load();
}
