/// Pesquisa de clima com nota de 1 a [scale].
class ClimateSurvey {
  const ClimateSurvey({
    required this.id,
    required this.title,
    required this.question,
    required this.legend,
    required this.scale,
    required this.answerLabel,
    required this.answeredLabel,
    this.score,
  });

  factory ClimateSurvey.fromJson(Map<String, dynamic> json) => ClimateSurvey(
        id: json['id'] as String,
        title: json['title'] as String,
        question: json['question'] as String,
        legend: json['legend'] as String,
        scale: json['scale'] as int,
        answerLabel: json['answerLabel'] as String,
        answeredLabel: json['answeredLabel'] as String,
        score: json['score'] as int?,
      );

  final String id;
  final String title;
  final String question;
  final String legend;
  final int scale;
  final String answerLabel;
  final String answeredLabel;

  /// Nota enviada; nula enquanto não respondida.
  final int? score;

  bool get answered => score != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'question': question,
        'legend': legend,
        'scale': scale,
        'answerLabel': answerLabel,
        'answeredLabel': answeredLabel,
        'score': score,
      };
}
