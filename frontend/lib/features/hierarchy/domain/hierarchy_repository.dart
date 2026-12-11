import 'hierarchy_data.dart';

/// Fonte dos dados da Hierarquia (mock, API real...).
abstract interface class HierarchyRepository {
  /// Lança ApiException em caso de falha.
  Future<HierarchyData> load();
}
