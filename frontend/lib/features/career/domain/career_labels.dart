/// Textos da página que vêm da API.
class CareerLabels {
  const CareerLabels(this._values);

  factory CareerLabels.fromJson(Map<String, dynamic> json) =>
      CareerLabels({for (final e in json.entries) e.key: e.value as String});

  final Map<String, String> _values;

  // Lê um texto; vazio se a API não mandar
  String _get(String key) => _values[key] ?? '';

  // Troca os {campos} do texto pelos valores
  String _fill(String key, Map<String, Object> values) {
    var text = _get(key);
    values.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
    return text;
  }

  String get editProfile => _get('editProfile');
  String get editMessage => _get('editMessage');
  String get manager => _get('manager');
  String get since => _get('since');
  String get level => _get('level');
  String get careerPathTitle => _get('careerPathTitle');
  String get orgTitle => _get('orgTitle');
  String get you => _get('you');
  String get pdiTitle => _get('pdiTitle');
  String get statusLabel => _get('statusLabel');
  String get save => _get('save');
  String get pdiUpdated => _get('pdiUpdated');
  String get tracksTitle => _get('tracksTitle');
  String get allTracks => _get('allTracks');
  String get competenciesTitle => _get('competenciesTitle');
  String get feedbacksTitle => _get('feedbacksTitle');
  String get certificatesTitle => _get('certificatesTitle');
  String get noTracks => _get('noTracks');

  String careerTrack(String track) => _fill('careerTrack', {'track': track});
  String nextLevelTitle(String role) => _fill('nextLevelTitle', {'role': role});
  String pdiCycle(int year) => _fill('pdiCycle', {'year': year});
  String deadline(String date) => _fill('deadline', {'date': date});

  /// "Você reporta a X e trabalha com mais N pessoas do time de Y."
  String orgSummary({required String manager, required int peers, required String team}) {
    final key = switch (peers) { 0 => 'orgSummaryAlone', 1 => 'orgSummaryOne', _ => 'orgSummary' };
    return _fill(key, {'manager': manager, 'n': peers, 'team': team});
  }

  Map<String, dynamic> toJson() => Map.of(_values);
}
