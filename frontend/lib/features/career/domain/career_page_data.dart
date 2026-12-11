import 'career_labels.dart';
import 'career_profile.dart';
import 'career_step.dart';
import 'career_step_state.dart';
import 'certificate.dart';
import 'competency.dart';
import 'next_level_requirement.dart';
import 'org_position_data.dart';
import 'pdi_goal.dart';
import 'received_feedback.dart';
import 'track_progress.dart';

export 'career_labels.dart';
export 'career_profile.dart';
export 'career_step.dart';
export 'career_step_state.dart';
export 'certificate.dart';
export 'competency.dart';
export 'next_level_requirement.dart';
export 'org_position_data.dart';
export 'pdi_goal.dart';
export 'pdi_status.dart';
export 'received_feedback.dart';
export 'track_progress.dart';

/// Tudo o que a página PDI mostra (GET /career).
class CareerPageData {
  const CareerPageData({
    required this.labels,
    required this.profile,
    required this.careerTrack,
    required this.steps,
    required this.requirements,
    required this.org,
    required this.pdiCycle,
    required this.pdi,
    required this.tracks,
    required this.competencies,
    required this.feedbacks,
    required this.certificates,
  });

  factory CareerPageData.fromJson(Map<String, dynamic> json) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        [for (final item in json[key] as List) parse(item as Map<String, dynamic>)];
    return CareerPageData(
      labels: CareerLabels.fromJson(json['labels'] as Map<String, dynamic>),
      profile: CareerProfile.fromJson(json['profile'] as Map<String, dynamic>),
      careerTrack: json['careerTrack'] as String,
      steps: list('steps', CareerStep.fromJson),
      requirements: list('requirements', NextLevelRequirement.fromJson),
      org: OrgPositionData.fromJson(json['org'] as Map<String, dynamic>),
      pdiCycle: json['pdiCycle'] as int,
      pdi: list('pdi', PdiGoal.fromJson),
      tracks: list('tracks', TrackProgress.fromJson),
      competencies: list('competencies', Competency.fromJson),
      feedbacks: list('feedbacks', ReceivedFeedback.fromJson),
      certificates: list('certificates', Certificate.fromJson),
    );
  }

  final CareerLabels labels;
  final CareerProfile profile;

  /// Trilha de carreira (ex.: "Produto").
  final String careerTrack;
  final List<CareerStep> steps;
  final List<NextLevelRequirement> requirements;
  final OrgPositionData org;
  final int pdiCycle;
  final List<PdiGoal> pdi;
  final List<TrackProgress> tracks;
  final List<Competency> competencies;
  final List<ReceivedFeedback> feedbacks;
  final List<Certificate> certificates;

  /// Próxima etapa (a primeira depois da atual); nula se não houver.
  CareerStep? get nextStep {
    final current = steps.indexWhere((s) => s.state == CareerStepState.current);
    return current >= 0 && current + 1 < steps.length ? steps[current + 1] : null;
  }

  /// Cópia com uma meta do PDI trocada (mesmo id).
  CareerPageData withGoal(PdiGoal goal) => CareerPageData(
        labels: labels,
        profile: profile,
        careerTrack: careerTrack,
        steps: steps,
        requirements: requirements,
        org: org,
        pdiCycle: pdiCycle,
        pdi: [for (final g in pdi) g.id == goal.id ? goal : g],
        tracks: tracks,
        competencies: competencies,
        feedbacks: feedbacks,
        certificates: certificates,
      );

  Map<String, dynamic> toJson() => {
        'labels': labels.toJson(),
        'profile': profile.toJson(),
        'careerTrack': careerTrack,
        'steps': [for (final s in steps) s.toJson()],
        'requirements': [for (final r in requirements) r.toJson()],
        'org': org.toJson(),
        'pdiCycle': pdiCycle,
        'pdi': [for (final g in pdi) g.toJson()],
        'tracks': [for (final t in tracks) t.toJson()],
        'competencies': [for (final c in competencies) c.toJson()],
        'feedbacks': [for (final f in feedbacks) f.toJson()],
        'certificates': [for (final c in certificates) c.toJson()],
      };

  /// Dados de mentira só para dar forma ao esqueleto de carregamento.
  static final placeholder = () {
    Map<String, dynamic> person(String id) =>
        {'id': id, 'name': 'Nome Sobrenome', 'role': 'Cargo da pessoa', 'department': 'produto', 'photoUrl': null};
    return CareerPageData.fromJson({
      'labels': <String, dynamic>{},
      'profile': {
        'name': 'Nome Sobrenome',
        'email': 'nome.sobrenome@empresa.com',
        'role': 'Cargo atual',
        'team': 'Time',
        'status': 'Status',
        'since': '000/0000',
        'level': 'Nível atual',
        'manager': 'Nome do gestor',
      },
      'careerTrack': 'Trilha',
      'steps': [
        for (final state in ['concluido', 'atual', 'proximo', 'futuro'])
          {'id': state, 'role': 'Cargo da etapa', 'period': 'Período', 'state': state},
      ],
      'requirements': [for (var i = 0; i < 4; i++) {'title': 'Meta para o próximo nível', 'value': 50}],
      'org': {
        'chain': [person('a'), person('b')],
        'me': person('c'),
        'peers': [person('d'), person('e')],
      },
      'pdiCycle': 2026,
      'pdi': [
        for (var i = 0; i < 3; i++)
          {'id': 'p$i', 'title': 'Meta do plano de desenvolvimento', 'deadline': '000/0000', 'status': 'em-andamento'},
      ],
      'tracks': [for (var i = 0; i < 2; i++) {'id': 't$i', 'title': 'Trilha carregando', 'value': 50}],
      'competencies': [for (var i = 0; i < 4; i++) {'name': 'Competência', 'value': 50}],
      'feedbacks': [for (var i = 0; i < 2; i++) {'author': person('f$i'), 'text': 'Texto do feedback recebido.'}],
      'certificates': [{'title': 'Certificado', 'date': 'Data de conclusão'}],
    });
  }();
}
