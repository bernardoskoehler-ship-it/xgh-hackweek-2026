import 'mood_option.dart';

/// Parcela de um humor na semana (ex.: Bem 40%).
class MoodDistribution {
  const MoodDistribution({required this.mood, required this.percent});

  factory MoodDistribution.fromJson(Map<String, dynamic> json) => MoodDistribution(
        mood: MoodOption.fromJson(json['mood'] as String),
        percent: json['percent'] as int,
      );

  final MoodOption mood;

  /// De 0 a 100.
  final int percent;

  /// De 0.0 a 1.0, para a barra de progresso.
  double get value => percent / 100;

  Map<String, dynamic> toJson() => {'mood': mood.toJson(), 'percent': percent};
}
