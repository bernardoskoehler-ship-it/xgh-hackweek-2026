import 'open_position.dart';
import 'org_person.dart';

/// Nó da árvore da hierarquia. Para um tipo novo de nó, crie outra subclasse.
sealed class OrgNode {
  const OrgNode({required this.depth});

  String get id;

  /// Nível na árvore: 0 = raiz (CEO), 1 = gerentes...
  final int depth;
}

/// Pessoa e seus liderados diretos (pessoas e vagas).
final class PersonNode extends OrgNode {
  const PersonNode({required this.person, required this.children, required super.depth});

  final OrgPerson person;
  final List<OrgNode> children;

  @override
  String get id => person.id;

  /// Quantidade de pessoas lideradas diretamente (sem contar vagas).
  int get directReports => children.whereType<PersonNode>().length;
}

/// Vaga aberta pendurada no gestor.
final class OpenPositionNode extends OrgNode {
  const OpenPositionNode({required this.position, required super.depth});

  final OpenPosition position;

  @override
  String get id => position.id;
}
