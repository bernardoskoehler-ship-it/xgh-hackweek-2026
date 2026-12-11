import 'climate_survey.dart';
import 'mood_distribution.dart';
import 'mood_option.dart';
import 'open_survey.dart';
import 'suggestion.dart';
import 'surveys_labels.dart';

export 'climate_survey.dart';
export 'mood_distribution.dart';
export 'mood_option.dart';
export 'open_survey.dart';
export 'suggestion.dart';
export 'surveys_labels.dart';

/// Tudo o que a página Pesquisas e feedback exibe.
class SurveysPageData {
  const SurveysPageData({
    required this.title,
    required this.subtitle,
    required this.labels,
    required this.climate,
    required this.openSurveys,
    required this.weeklyMood,
    required this.suggestionsTitle,
    required this.suggestions,
    this.moodToday,
  });

  /// Junta as respostas de GET /surveys e GET /suggestions.
  factory SurveysPageData.fromJson(Map<String, dynamic> json) {
    final page = json['surveys'] as Map<String, dynamic>;
    final suggestions = json['suggestions'] as Map<String, dynamic>;
    List<T> list<T>(Object? items, T Function(Map<String, dynamic>) fromJson) =>
        [for (final item in items as List) fromJson(item as Map<String, dynamic>)];
    final moodToday = page['moodToday'] as String?;

    return SurveysPageData(
      title: page['title'] as String,
      subtitle: page['subtitle'] as String,
      labels: SurveysLabels.fromJson(page['labels'] as Map<String, dynamic>),
      climate: ClimateSurvey.fromJson(page['climate'] as Map<String, dynamic>),
      openSurveys: list(page['openSurveys'], OpenSurvey.fromJson),
      weeklyMood: list(page['weeklyMood'], MoodDistribution.fromJson),
      suggestionsTitle: suggestions['title'] as String,
      suggestions: list(suggestions['items'], Suggestion.fromJson),
      moodToday: moodToday == null ? null : MoodOption.fromJson(moodToday),
    );
  }

  final String title;
  final String subtitle;
  final SurveysLabels labels;
  final ClimateSurvey climate;
  final List<OpenSurvey> openSurveys;
  final List<MoodDistribution> weeklyMood;
  final String suggestionsTitle;
  final List<Suggestion> suggestions;

  /// Humor já registrado hoje; nulo se ainda não registrou.
  final MoodOption? moodToday;

  Map<String, dynamic> toJson() => {
        'surveys': {
          'title': title,
          'subtitle': subtitle,
          'labels': labels.toJson(),
          'climate': climate.toJson(),
          'openSurveys': [for (final s in openSurveys) s.toJson()],
          'weeklyMood': [for (final m in weeklyMood) m.toJson()],
          'moodToday': moodToday?.toJson(),
        },
        'suggestions': {
          'title': suggestionsTitle,
          'items': [for (final s in suggestions) s.toJson()],
        },
      };

  /// Dados falsos só para dar forma ao esqueleto durante o carregamento.
  static const placeholder = SurveysPageData(
    title: 'Carregando página',
    subtitle: 'Carregando descrição',
    labels: SurveysLabels(
      moodTitle: 'Carregando pergunta',
      moodRecorded: '',
      moodAlreadyRecorded: '',
      feedbackTitle: 'Carregando',
      subjectLabel: 'Campo',
      messageLabel: 'Campo',
      anonymousLabel: 'Carregando opção',
      sendLabel: 'Ação',
      feedbackSent: '',
      openSurveysTitle: 'Carregando',
      openingSurvey: '',
      answerSentTitle: '',
      answerSentMessage: '',
      weeklyMoodTitle: 'Carregando',
    ),
    climate: ClimateSurvey(
      id: 'p',
      title: 'Carregando',
      question: 'Carregando a pergunta da pesquisa de clima',
      legend: 'Carregando legenda',
      scale: 5,
      answerLabel: 'Ação',
      answeredLabel: '',
    ),
    openSurveys: [
      OpenSurvey(id: 'p1', title: 'Pesquisa', status: 'Status'),
      OpenSurvey(id: 'p2', title: 'Pesquisa', status: 'Status'),
    ],
    weeklyMood: [
      MoodDistribution(mood: MoodOption.great, percent: 25),
      MoodDistribution(mood: MoodOption.good, percent: 25),
      MoodDistribution(mood: MoodOption.neutral, percent: 25),
      MoodDistribution(mood: MoodOption.hard, percent: 25),
    ],
    suggestionsTitle: 'Carregando',
    suggestions: [
      Suggestion(id: 'p1', subject: 'Sugestão', status: 'Status'),
      Suggestion(id: 'p2', subject: 'Sugestão', status: 'Status'),
      Suggestion(id: 'p3', subject: 'Sugestão', status: 'Status'),
    ],
  );
}
