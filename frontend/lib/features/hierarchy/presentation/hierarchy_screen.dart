import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/layout/screen_size.dart';
import '../../../core/state/view_status.dart';
import '../../../design_system/nexus_design_system.dart';
import '../domain/hierarchy_data.dart';
import '../domain/hierarchy_repository.dart';
import '../domain/hierarchy_tree_builder.dart';
import 'hierarchy_controller.dart';
import 'widgets/department_legend.dart';
import 'widgets/hierarchy_header.dart';
import 'widgets/hierarchy_list_view.dart';
import 'widgets/org_tree_view.dart';
import 'widgets/person_details_panel.dart';
import 'widgets/stats_row.dart';
import 'widgets/view_tabs.dart';

/// Conteúdo da página Hierarquia. Recebe o repositório (abstrato) pelo
/// construtor e a faixa de tela para o layout.
class HierarchyScreen extends StatefulWidget {
  const HierarchyScreen({super.key, required this.repository, required this.screenSize});

  final HierarchyRepository repository;
  final ScreenSize screenSize;

  @override
  State<HierarchyScreen> createState() => _HierarchyScreenState();
}

class _HierarchyScreenState extends State<HierarchyScreen> {
  /// Largura do painel de detalhes no desktop.
  static const _panelWidth = 320.0;

  /// Árvore de mentira para o esqueleto.
  static final _placeholderTree = const HierarchyTreeBuilder().build(HierarchyData.placeholder);

  late final _controller = HierarchyController(widget.repository);

  bool get _isDesktop => widget.screenSize == ScreenSize.desktop;

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _copyEmail(HierarchyLabels labels, String email) async {
    await Clipboard.setData(ClipboardData(text: email));
    if (mounted) _showSnack(labels.emailCopied);
  }

  // Seleciona; fora do desktop os detalhes abrem em bottom sheet
  Future<void> _select(HierarchyLabels labels, OrgPerson person) async {
    _controller.select(person.id);
    if (_isDesktop) return;
    await NexusBottomSheet.show<void>(
      context,
      child: Builder(
        builder: (sheetContext) => PersonDetailsPanel(
          person: person,
          framed: false,
          emptyLabel: labels.selectPerson,
          copyLabel: labels.copyEmail,
          closeLabel: labels.close,
          onCopyEmail: (email) => _copyEmail(labels, email),
          onClose: () => Navigator.pop(sheetContext),
        ),
      ),
    );
    _controller.clearSelection();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => switch (_controller.status) {
        ViewStatus.error => NexusEmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Não foi possível carregar',
            message: _controller.errorMessage ?? 'Tente novamente.',
            actionLabel: 'Tentar de novo',
            onAction: _controller.load,
          ),
        ViewStatus.initial || ViewStatus.loading => NexusSkeleton(
            isLoading: true,
            child: _buildContent(HierarchyData.placeholder, _placeholderTree),
          ),
        ViewStatus.success => _buildContent(_controller.data!, _controller.tree!),
      },
    );
  }

  Widget _buildContent(HierarchyData data, HierarchyTree tree) {
    final labels = data.labels;
    final main = _buildMainCard(data, tree);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HierarchyHeader(
          title: data.title,
          subtitle: data.subtitle,
          searchHint: labels.searchHint,
          exportLabel: labels.exportPdf,
          editLabel: labels.editStructure,
          onSearch: _controller.search,
          onExport: () => _showSnack(labels.exportMessage),
          onEdit: () => _showSnack(labels.editMessage),
        ),
        const SizedBox(height: AppSpacing.lg),
        StatsRow(
          stacked: widget.screenSize == ScreenSize.mobile,
          items: [
            (label: labels.peopleCard, value: data.peopleCount, detail: labels.teamsCount(data.teamCount)),
            (label: labels.positionsCard, value: data.positionCount, detail: labels.teamsCount(data.positionTeamCount)),
          ],
        ),
        const SizedBox(height: AppSpacing.gutter),
        if (_isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: main),
              const SizedBox(width: AppSpacing.gutter),
              SizedBox(
                width: _panelWidth,
                child: PersonDetailsPanel(
                  person: _controller.selected,
                  emptyLabel: labels.selectPerson,
                  copyLabel: labels.copyEmail,
                  closeLabel: labels.close,
                  onCopyEmail: (email) => _copyEmail(labels, email),
                  onClose: _controller.clearSelection,
                ),
              ),
            ],
          )
        else
          main,
      ],
    );
  }

  // Abas, legenda e a árvore ou a lista
  Widget _buildMainCard(HierarchyData data, HierarchyTree tree) {
    final labels = data.labels;
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ViewTabs(
                selected: _controller.tab,
                treeLabel: labels.treeTab,
                listLabel: labels.listTab,
                expandAllLabel: labels.expandAll,
                collapseAllLabel: labels.collapseAll,
                onSelected: _controller.selectTab,
                onExpandAll: _controller.expandAll,
                onCollapseAll: _controller.collapseAll,
              ),
              DepartmentLegend(departments: Department.teams, openPositionLabel: labels.openPosition),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildBody(labels, tree),
        ],
      ),
    );
  }

  Widget _buildBody(HierarchyLabels labels, HierarchyTree tree) {
    if (_controller.hasNoResults) {
      return NexusEmptyState(icon: Icons.search_off_outlined, title: labels.noResults);
    }
    void openPosition(OpenPosition _) => _showSnack(labels.openPositionMessage);
    final selectedId = _controller.selected?.id;

    return switch (_controller.tab) {
      HierarchyTab.tree => OrgTreeView(
          root: tree.root,
          visibleIds: _controller.visibleIds,
          isExpanded: _controller.status == ViewStatus.success ? _controller.isExpanded : (_) => true,
          selectedId: selectedId,
          query: _controller.query,
          openPositionLabel: labels.openPosition,
          showReportsLabel: labels.showReports,
          hideReportsLabel: labels.hideReports,
          onToggle: _controller.toggle,
          onSelect: (person) => _select(labels, person),
          onOpenPosition: openPosition,
        ),
      HierarchyTab.list => HierarchyListView(
          people: _controller.listPeople,
          positions: _controller.listPositions,
          selectedId: selectedId,
          query: _controller.query,
          openPositionLabel: labels.openPosition,
          onSelect: (person) => _select(labels, person),
          onOpenPosition: openPosition,
        ),
    };
  }
}
