import '../../../core/text/remove_accents.dart';
import 'hierarchy_data.dart';
import 'org_node.dart';

export 'org_node.dart';

/// Árvore pronta e consultas sobre ela (caminho até a raiz, níveis...).
class HierarchyTree {
  HierarchyTree._(this.root, this._parentOf, this._nodes);

  final PersonNode root;
  final Map<String, String> _parentOf;

  /// Todos os nós de pessoa, em pré-ordem (raiz primeiro).
  final List<PersonNode> _nodes;

  List<PersonNode> get personNodes => _nodes;

  /// Ids das pessoas que têm liderados (podem abrir e fechar).
  Set<String> get expandableIds => {for (final n in _nodes) if (n.children.isNotEmpty) n.id};

  /// Estado inicial: CEO e gerentes abertos, o resto fechado.
  Set<String> get initiallyExpanded =>
      {for (final n in _nodes) if (n.depth <= 1 && n.children.isNotEmpty) n.id};

  /// Gestores de [id] até a raiz (sem incluir a própria pessoa).
  List<String> ancestorsOf(String id) {
    final result = <String>[];
    var current = _parentOf[id];
    while (current != null) {
      result.add(current);
      current = _parentOf[current];
    }
    return result;
  }

  /// Pessoas ordenadas por nível e depois por nome (para a aba Lista).
  List<PersonNode> get sortedByLevel => [..._nodes]..sort((a, b) {
      final byDepth = a.depth.compareTo(b.depth);
      return byDepth != 0 ? byDepth : removeAccents(a.person.name).compareTo(removeAccents(b.person.name));
    });
}

/// Monta a árvore a partir das listas planas de pessoas e vagas.
class HierarchyTreeBuilder {
  const HierarchyTreeBuilder();

  HierarchyTree build(HierarchyData data) {
    final ids = {for (final p in data.people) p.id};
    final root = data.people.firstWhere(
      (p) => p.managerId == null,
      orElse: () => throw const FormatException('Hierarquia sem raiz'),
    );

    // Liderados por gestor; quem aponta para um gestor inexistente fica sob a raiz
    final peopleByManager = <String, List<OrgPerson>>{};
    for (final person in data.people) {
      if (person.id == root.id) continue;
      final manager = ids.contains(person.managerId) ? person.managerId! : root.id;
      peopleByManager.putIfAbsent(manager, () => []).add(person);
    }
    final positionsByManager = <String, List<OpenPosition>>{};
    for (final position in data.openPositions) {
      final manager = ids.contains(position.managerId) ? position.managerId : root.id;
      positionsByManager.putIfAbsent(manager, () => []).add(position);
    }

    final parentOf = <String, String>{};
    final nodes = <PersonNode>[];
    final visited = <String>{};

    PersonNode buildNode(OrgPerson person, int depth) {
      visited.add(person.id);
      final children = <OrgNode>[];
      final node = PersonNode(person: person, children: children, depth: depth);
      nodes.add(node);
      for (final report in peopleByManager[person.id] ?? const <OrgPerson>[]) {
        if (visited.contains(report.id)) continue; // evita ciclos
        parentOf[report.id] = person.id;
        children.add(buildNode(report, depth + 1));
      }
      // Vagas depois das pessoas
      for (final position in positionsByManager[person.id] ?? const <OpenPosition>[]) {
        parentOf[position.id] = person.id;
        children.add(OpenPositionNode(position: position, depth: depth + 1));
      }
      return node;
    }

    return HierarchyTree._(buildNode(root, 0), parentOf, nodes);
  }
}
