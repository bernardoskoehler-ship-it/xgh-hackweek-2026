/// Opções de humor. A faixa de humor e o "Humor da semana" são montados a
/// partir desta lista: para uma opção nova, basta incluí-la aqui.
enum MoodOption {
  great('otimo', 'Ótimo'),
  good('bem', 'Bem'),
  neutral('neutro', 'Neutro'),
  hard('dificil', 'Difícil');

  const MoodOption(this.id, this.label);

  /// Valor usado no JSON da API.
  final String id;
  final String label;

  static MoodOption fromJson(String id) => values.firstWhere(
        (m) => m.id == id,
        orElse: () => throw FormatException('Humor desconhecido: $id'),
      );

  String toJson() => id;
}
