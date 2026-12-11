import 'onboarding_step.dart';

/// Guia de onboarding: passos e os textos de "feito" e "pendente".
class OnboardingGuide {
  const OnboardingGuide({
    required this.title,
    required this.doneLabel,
    required this.pendingLabel,
    required this.steps,
  });

  factory OnboardingGuide.fromJson(Map<String, dynamic> json) => OnboardingGuide(
        title: json['title'] as String,
        doneLabel: json['doneLabel'] as String,
        pendingLabel: json['pendingLabel'] as String,
        steps: [
          for (final step in json['steps'] as List) OnboardingStep.fromJson(step as Map<String, dynamic>),
        ],
      );

  final String title;
  final String doneLabel;
  final String pendingLabel;
  final List<OnboardingStep> steps;
}
