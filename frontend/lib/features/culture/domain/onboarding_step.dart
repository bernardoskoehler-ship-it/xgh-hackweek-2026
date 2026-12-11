/// Passo do guia de onboarding.
class OnboardingStep {
  const OnboardingStep({required this.id, required this.title, required this.done});

  factory OnboardingStep.fromJson(Map<String, dynamic> json) => OnboardingStep(
        id: json['id'] as String,
        title: json['title'] as String,
        done: json['done'] as bool,
      );

  final String id;
  final String title;
  final bool done;

  OnboardingStep copyWith({bool? done}) => OnboardingStep(id: id, title: title, done: done ?? this.done);
}
