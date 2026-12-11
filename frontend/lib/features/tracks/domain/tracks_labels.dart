/// Textos da página que vêm da API.
class TracksLabels {
  const TracksLabels(this._values);

  factory TracksLabels.fromJson(Map<String, dynamic> json) =>
      TracksLabels({for (final e in json.entries) e.key: e.value as String});

  final Map<String, String> _values;

  // Lê um texto; vazio se a API não mandar
  String _get(String key) => _values[key] ?? '';

  // Troca os {campos} do texto pelos valores
  String _fill(String key, Map<String, Object> values) {
    var text = _get(key);
    values.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
    return text;
  }

  String get searchHint => _get('searchHint');
  String get inProgressCard => _get('inProgressCard');
  String get completedCard => _get('completedCard');
  String get noneCompleted => _get('noneCompleted');
  String get hoursCard => _get('hoursCard');
  String get hoursDetail => _get('hoursDetail');
  String get certificatesCard => _get('certificatesCard');
  String get continueEyebrow => _get('continueEyebrow');
  String get continueButton => _get('continueButton');
  String get progress => _get('progress');
  String get completed => _get('completed');
  String get start => _get('start');
  String get continueLabel => _get('continue');
  String get certificate => _get('certificate');
  String get certificateMessage => _get('certificateMessage');
  String get emptyFilter => _get('emptyFilter');
  String get completedTitle => _get('completedTitle');
  String get completedMessage => _get('completedMessage');
  String get evolutionTitle => _get('evolutionTitle');
  String get competenciesTitle => _get('competenciesTitle');
  String get deadlinesTitle => _get('deadlinesTitle');

  String availableCount(int n) => _fill('availableCount', {'n': n});
  String hoursValue(int n) => _fill('hoursValue', {'n': n});
  String certificatesDetail(int n) => _get(n == 1 ? 'certificatesDetail' : 'certificatesDetailPlural');
  String modulesCount(int n) => _fill('modulesCount', {'n': n});
  String evolutionText(int year) => _fill('evolutionText', {'year': year});
  String yearGoal(int n) => _fill('yearGoal', {'n': n});

  /// "Módulo 4 de 5 · Valores no dia a dia · 25 min restantes".
  String continueDetail({required int current, required int total, required String module, required int minutes}) =>
      _fill('continueDetail', {'current': current, 'total': total, 'module': module, 'minutes': minutes});

  Map<String, dynamic> toJson() => Map.of(_values);
}
