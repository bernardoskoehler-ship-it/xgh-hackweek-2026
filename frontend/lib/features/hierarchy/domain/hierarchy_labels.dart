/// Textos da página que vêm da API.
class HierarchyLabels {
  const HierarchyLabels(this._values);

  factory HierarchyLabels.fromJson(Map<String, dynamic> json) =>
      HierarchyLabels({for (final e in json.entries) e.key: e.value as String});

  final Map<String, String> _values;

  // Lê um texto; vazio se a API não mandar
  String _get(String key) => _values[key] ?? '';

  String get searchHint => _get('searchHint');
  String get exportPdf => _get('exportPdf');
  String get exportMessage => _get('exportMessage');
  String get editStructure => _get('editStructure');
  String get editMessage => _get('editMessage');
  String get peopleCard => _get('peopleCard');
  String get positionsCard => _get('positionsCard');
  String get treeTab => _get('treeTab');
  String get listTab => _get('listTab');
  String get expandAll => _get('expandAll');
  String get collapseAll => _get('collapseAll');
  String get openPosition => _get('openPosition');
  String get openPositionMessage => _get('openPositionMessage');
  String get showReports => _get('showReports');
  String get hideReports => _get('hideReports');
  String get noResults => _get('noResults');
  String get selectPerson => _get('selectPerson');
  String get copyEmail => _get('copyEmail');
  String get emailCopied => _get('emailCopied');
  String get close => _get('close');

  /// "em {n} times" com o número preenchido.
  String teamsCount(int n) => _get('teamsCount').replaceAll('{n}', '$n');

  Map<String, dynamic> toJson() => Map.of(_values);
}
