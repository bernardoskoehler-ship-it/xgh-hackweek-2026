import 'career_step_state.dart';

/// Etapa do caminho de carreira.
class CareerStep {
  const CareerStep({required this.id, required this.role, required this.period, required this.state});

  factory CareerStep.fromJson(Map<String, dynamic> json) => CareerStep(
        id: json['id'] as String,
        role: json['role'] as String,
        period: json['period'] as String,
        state: CareerStepState.fromJson(json['state'] as String),
      );

  final String id;
  final String role;
  final String period;
  final CareerStepState state;

  Map<String, dynamic> toJson() => {'id': id, 'role': role, 'period': period, 'state': state.toJson()};
}
