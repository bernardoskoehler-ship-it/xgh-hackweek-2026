import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../domain/hierarchy_data.dart';
import '../../domain/org_node.dart';
import 'open_position_tile.dart';
import 'person_node_tile.dart';

/// Árvore: CEO no topo, uma coluna por gerente e, em cada coluna, os
/// liderados abaixo (recuados e ligados por linha). Rola na horizontal.
class OrgTreeView extends StatelessWidget {
  const OrgTreeView({
    super.key,
    required this.root,
    required this.visibleIds,
    required this.isExpanded,
    required this.selectedId,
    required this.query,
    required this.openPositionLabel,
    required this.showReportsLabel,
    required this.hideReportsLabel,
    required this.onToggle,
    required this.onSelect,
    required this.onOpenPosition,
  });

  final PersonNode root;

  /// Ids visíveis durante a busca; nulo = todos.
  final Set<String>? visibleIds;
  final bool Function(String id) isExpanded;
  final String? selectedId;
  final String query;
  final String openPositionLabel;
  final String showReportsLabel;
  final String hideReportsLabel;
  final ValueChanged<String> onToggle;
  final ValueChanged<OrgPerson> onSelect;
  final ValueChanged<OpenPosition> onOpenPosition;

  static const _columnWidth = 240.0;
  static const _columnGap = AppSpacing.md;
  static const _line = 2.0;
  static const _lineColor = AppColors.border;
  static const _connector = AppSpacing.md;

  // Filhos que aparecem (na busca, só pessoas no caminho)
  List<OrgNode> _visibleChildren(PersonNode node) => [
        for (final child in node.children)
          if (visibleIds == null || (child is PersonNode && visibleIds!.contains(child.id))) child,
      ];

  @override
  Widget build(BuildContext context) {
    final columns = isExpanded(root.id) ? _visibleChildren(root) : const <OrgNode>[];
    final width = columns.isEmpty ? _columnWidth : columns.length * _columnWidth + (columns.length - 1) * _columnGap;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Center(
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  SizedBox(width: _columnWidth, child: _tile(root)),
                  if (columns.isNotEmpty) ...[
                    _verticalLine(),
                    // Linha horizontal do centro da primeira ao centro da última coluna
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _columnWidth / 2),
                      child: Container(height: _line, color: _lineColor),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: _columnGap,
                      children: [for (final node in columns) _column(node)],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Coluna de um gerente: conector, etiqueta do time e a subárvore
  Widget _column(OrgNode node) {
    final department = switch (node) {
      PersonNode(:final person) => person.department,
      OpenPositionNode(:final position) => position.department,
    };
    return SizedBox(
      width: _columnWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _verticalLine(),
          Center(
            child: CategoryTag(
              label: department.label,
              background: department.background,
              foreground: department.foreground,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _subtree(node),
        ],
      ),
    );
  }

  Widget _subtree(OrgNode node) {
    return switch (node) {
      OpenPositionNode(:final position) => OpenPositionTile(
          label: openPositionLabel,
          role: position.role,
          onTap: () => onOpenPosition(position),
        ),
      PersonNode() => _personSubtree(node),
    };
  }

  // Pessoa e, se aberta, os liderados recuados com a linha vertical à esquerda
  Widget _personSubtree(PersonNode node) {
    final children = isExpanded(node.id) ? _visibleChildren(node) : const <OrgNode>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tile(node),
        if (children.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: DecoratedBox(
              decoration: const BoxDecoration(border: Border(left: BorderSide(color: _lineColor, width: _line))),
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final child in children)
                      Padding(padding: const EdgeInsets.only(top: AppSpacing.sm), child: _subtree(child)),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _tile(PersonNode node) {
    return PersonNodeTile(
      person: node.person,
      directReports: node.directReports,
      canToggle: _visibleChildren(node).isNotEmpty,
      expanded: isExpanded(node.id),
      selected: node.id == selectedId,
      query: query,
      showReportsLabel: showReportsLabel,
      hideReportsLabel: hideReportsLabel,
      onSelect: () => onSelect(node.person),
      onToggle: () => onToggle(node.id),
    );
  }

  static Widget _verticalLine() => Center(child: Container(width: _line, height: _connector, color: _lineColor));
}
