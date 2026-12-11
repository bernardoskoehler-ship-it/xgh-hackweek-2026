/// Progresso geral do onboarding e a ação "Continuar".
class OnboardingProgress {
  const OnboardingProgress({
    required this.title,
    required this.label,
    required this.value,
    required this.nextStep,
    required this.actionLabel,
    required this.actionMessage,
  });

  factory OnboardingProgress.fromJson(Map<String, dynamic> json) => OnboardingProgress(
        title: json['title'] as String,
        label: json['label'] as String,
        value: (json['value'] as num).toDouble(),
        nextStep: json['nextStep'] as String,
        actionLabel: json['actionLabel'] as String,
        actionMessage: json['actionMessage'] as String,
      );

  final String title;
  final String label;

  /// De 0.0 a 1.0, como veio da API.
  final double value;
  final String nextStep;
  final String actionLabel;

  /// Mensagem mostrada ao tocar na ação.
  final String actionMessage;
}
