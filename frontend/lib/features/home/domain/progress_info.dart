/// Progresso de um processo (onboarding, trilha...).
class ProgressInfo {
  const ProgressInfo({required this.label, required this.value, required this.nextStep});

  factory ProgressInfo.fromJson(Map<String, dynamic> json) => ProgressInfo(
        label: json['label'] as String,
        value: (json['value'] as num).toDouble(),
        nextStep: json['nextStep'] as String,
      );

  /// Etapa atual, ex.: "Primeiros passos".
  final String label;

  /// Progresso de 0.0 a 1.0.
  final double value;

  /// Texto do próximo passo, ex.: "Próximo: ler o código de conduta".
  final String nextStep;

  Map<String, dynamic> toJson() => {'label': label, 'value': value, 'nextStep': nextStep};
}
