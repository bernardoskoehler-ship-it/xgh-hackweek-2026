import 'competency.dart';
import 'deadline.dart';
import 'track_item.dart';
import 'tracks_labels.dart';

export 'competency.dart';
export 'deadline.dart';
export 'track_filter.dart';
export 'track_item.dart';
export 'track_kind.dart';
export 'tracks_labels.dart';

/// Tudo o que a página Trilhas mostra (GET /tracks).
class TracksPageData {
  const TracksPageData({
    required this.title,
    required this.subtitle,
    required this.labels,
    required this.tracks,
    required this.competencies,
    required this.deadlines,
    required this.studyHours,
    required this.year,
    required this.yearProgress,
    required this.yearGoal,
  });

  factory TracksPageData.fromJson(Map<String, dynamic> json) => TracksPageData(
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        labels: TracksLabels.fromJson(json['labels'] as Map<String, dynamic>),
        tracks: [for (final t in json['tracks'] as List) TrackItem.fromJson(t as Map<String, dynamic>)],
        competencies: [
          for (final c in json['competencies'] as List) Competency.fromJson(c as Map<String, dynamic>),
        ],
        deadlines: [for (final d in json['deadlines'] as List) Deadline.fromJson(d as Map<String, dynamic>)],
        studyHours: json['studyHours'] as int,
        year: json['year'] as int,
        yearProgress: (json['yearProgress'] as num).round(),
        yearGoal: json['yearGoal'] as int,
      );

  final String title;
  final String subtitle;
  final TracksLabels labels;
  final List<TrackItem> tracks;
  final List<Competency> competencies;
  final List<Deadline> deadlines;

  /// Horas de estudo no trimestre.
  final int studyHours;
  final int year;

  /// Progresso geral do ano e a meta (0 a 100).
  final int yearProgress;
  final int yearGoal;

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'labels': labels.toJson(),
        'tracks': [for (final t in tracks) t.toJson()],
        'competencies': [for (final c in competencies) c.toJson()],
        'deadlines': [for (final d in deadlines) d.toJson()],
        'studyHours': studyHours,
        'year': year,
        'yearProgress': yearProgress,
        'yearGoal': yearGoal,
      };

  /// Dados de mentira só para dar forma ao esqueleto de carregamento.
  static final placeholder = TracksPageData.fromJson({
    'title': 'Carregando trilhas',
    'subtitle': 'Carregando a descrição da página',
    'labels': <String, dynamic>{},
    'tracks': [
      for (var i = 0; i < 3; i++)
        {
          'id': 'placeholder-$i',
          'title': 'Trilha carregando',
          'description': 'Descrição da trilha em carregamento',
          'kind': 'obrigatoria',
          'duration': '0 h',
          'level': 'Nível',
          'progress': 50,
          'modules': [
            {'title': 'Módulo', 'minutes': 10},
            {'title': 'Módulo', 'minutes': 10},
          ],
        },
    ],
    'competencies': [
      for (var i = 0; i < 4; i++) {'name': 'Competência', 'value': 50},
    ],
    'deadlines': [
      for (var i = 0; i < 3; i++) {'day': '00', 'month': 'MÊS', 'title': 'Prazo carregando', 'detail': 'Tipo'},
    ],
    'studyHours': 0,
    'year': 2026,
    'yearProgress': 50,
    'yearGoal': 80,
  });
}
