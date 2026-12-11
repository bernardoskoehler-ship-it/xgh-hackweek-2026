import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../domain/hierarchy_data.dart';
import '../domain/hierarchy_repository.dart';
import '../domain/hierarchy_tree_builder.dart';

/// Abas da página.
enum HierarchyTab { tree, list }

/// Estado da Hierarquia: nós abertos, pessoa selecionada, busca e aba.
/// A árvore em si é montada pelo [HierarchyTreeBuilder] (domínio).
class HierarchyController extends ChangeNotifier {
  HierarchyController(this._repository, {this._builder = const HierarchyTreeBuilder()});

  final HierarchyRepository _repository;
  final HierarchyTreeBuilder _builder;

  ViewStatus _status = ViewStatus.initial;
  HierarchyData? _data;
  HierarchyTree? _tree;
  String? _errorMessage;
  Set<String> _expanded = {};
  Set<String>? _expandedBeforeSearch;
  String _query = '';
  Set<String> _matches = {};
  String? _selectedId;
  HierarchyTab _tab = HierarchyTab.tree;
  bool _disposed = false;

  ViewStatus get status => _status;
  HierarchyData? get data => _data;
  HierarchyTree? get tree => _tree;
  String? get errorMessage => _errorMessage;
  String get query => _query;
  HierarchyTab get tab => _tab;
  bool get isSearching => _query.trim().isNotEmpty;

  /// Busca ativa e ninguém combinou.
  bool get hasNoResults => isSearching && _matches.isEmpty;

  bool isExpanded(String id) => _expanded.contains(id);

  /// Ids visíveis na busca (quem combina + seus gestores); nulo sem busca.
  Set<String>? get visibleIds {
    if (!isSearching) return null;
    return {
      ..._matches,
      for (final id in _matches) ..._tree!.ancestorsOf(id),
    };
  }

  OrgPerson? get selected {
    if (_selectedId == null) return null;
    for (final node in _tree?.personNodes ?? const <PersonNode>[]) {
      if (node.id == _selectedId) return node.person;
    }
    return null;
  }

  /// Aba Lista: por nível e nome; na busca, só quem combina.
  List<OrgPerson> get listPeople => [
        for (final node in _tree?.sortedByLevel ?? const <PersonNode>[])
          if (!isSearching || _matches.contains(node.id)) node.person,
      ];

  /// Vagas no fim da lista (escondidas durante a busca).
  List<OpenPosition> get listPositions => isSearching ? const [] : _data?.openPositions ?? const [];

  Future<void> load() async {
    _status = ViewStatus.loading;
    _notify();
    try {
      final data = await _repository.load();
      _data = data;
      _tree = _builder.build(data);
      _expanded = _tree!.initiallyExpanded;
      _status = ViewStatus.success;
    } catch (error) {
      _errorMessage = friendlyErrorMessage(error);
      _status = ViewStatus.error;
    }
    _notify();
  }

  /// Abre ou fecha só este nó; os outros mantêm o próprio estado.
  void toggle(String id) {
    _expanded = {..._expanded};
    if (!_expanded.remove(id)) _expanded.add(id);
    _notify();
  }

  void expandAll() {
    _expanded = _tree?.expandableIds ?? {};
    _notify();
  }

  /// Fecha tudo, deixando visíveis só a CEO e os gerentes.
  void collapseAll() {
    final root = _tree?.root;
    _expanded = {if (root != null && root.children.isNotEmpty) root.id};
    _notify();
  }

  /// Filtra por nome, cargo, time e e-mail e abre o caminho até quem combina.
  /// Ao limpar, volta ao estado de abertura de antes da busca.
  void search(String query) {
    final wasSearching = isSearching;
    _query = query;
    if (!isSearching) {
      if (wasSearching && _expandedBeforeSearch != null) _expanded = _expandedBeforeSearch!;
      _expandedBeforeSearch = null;
      _matches = {};
      _notify();
      return;
    }

    if (!wasSearching) _expandedBeforeSearch = {..._expanded};
    _matches = {
      for (final node in _tree?.personNodes ?? const <PersonNode>[])
        if (node.person.matches(query)) node.id,
    };
    _expanded = {
      ..._expandedBeforeSearch ?? const {},
      for (final id in _matches) ..._tree!.ancestorsOf(id),
    };
    _notify();
  }

  void select(String id) {
    _selectedId = id;
    _notify();
  }

  void clearSelection() {
    if (_selectedId == null) return;
    _selectedId = null;
    _notify();
  }

  void selectTab(HierarchyTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    _notify();
  }

  // Evita notificar depois que a página foi fechada
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
