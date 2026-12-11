import 'department.dart';
import 'hierarchy_labels.dart';
import 'open_position.dart';
import 'org_person.dart';

export 'department.dart';
export 'hierarchy_labels.dart';
export 'open_position.dart';
export 'org_person.dart';

/// Tudo o que vem de GET /hierarchy: textos, pessoas e vagas (listas planas).
class HierarchyData {
  const HierarchyData({
    required this.title,
    required this.subtitle,
    required this.labels,
    required this.people,
    required this.openPositions,
  });

  factory HierarchyData.fromJson(Map<String, dynamic> json) => HierarchyData(
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        labels: HierarchyLabels.fromJson(json['labels'] as Map<String, dynamic>),
        people: [for (final p in json['people'] as List) OrgPerson.fromJson(p as Map<String, dynamic>)],
        openPositions: [
          for (final v in json['openPositions'] as List) OpenPosition.fromJson(v as Map<String, dynamic>),
        ],
      );

  final String title;
  final String subtitle;
  final HierarchyLabels labels;
  final List<OrgPerson> people;
  final List<OpenPosition> openPositions;

  // Resumo calculado dos dados (nunca fixo)
  int get peopleCount => people.length;
  int get teamCount => {for (final p in people) if (p.department.isTeam) p.department}.length;
  int get positionCount => openPositions.length;
  int get positionTeamCount => {for (final v in openPositions) if (v.department.isTeam) v.department}.length;

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'labels': labels.toJson(),
        'people': [for (final p in people) p.toJson()],
        'openPositions': [for (final v in openPositions) v.toJson()],
      };

  /// Dados falsos só para dar forma ao esqueleto durante o carregamento.
  static const placeholder = HierarchyData(
    title: 'Carregando página',
    subtitle: 'Carregando a descrição da página',
    labels: HierarchyLabels({}),
    people: [
      OrgPerson(id: 'p0', name: 'Nome Sobrenome', role: 'Cargo', department: Department.board, email: 'email'),
      OrgPerson(id: 'p1', name: 'Nome Sobrenome', role: 'Cargo', department: Department.product, email: 'email', managerId: 'p0'),
      OrgPerson(id: 'p2', name: 'Nome Sobrenome', role: 'Cargo', department: Department.technology, email: 'email', managerId: 'p0'),
      OrgPerson(id: 'p3', name: 'Nome Sobrenome', role: 'Cargo', department: Department.commercial, email: 'email', managerId: 'p0'),
      OrgPerson(id: 'p4', name: 'Nome Sobrenome', role: 'Cargo', department: Department.peopleCulture, email: 'email', managerId: 'p0'),
    ],
    openPositions: [],
  );
}
