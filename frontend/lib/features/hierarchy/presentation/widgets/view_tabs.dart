import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/filter_pill.dart';
import '../hierarchy_controller.dart';

/// Abas Árvore/Lista e, na Árvore, os botões Expandir tudo e Recolher tudo.
class ViewTabs extends StatelessWidget {
  const ViewTabs({
    super.key,
    required this.selected,
    required this.treeLabel,
    required this.listLabel,
    required this.expandAllLabel,
    required this.collapseAllLabel,
    required this.onSelected,
    required this.onExpandAll,
    required this.onCollapseAll,
  });

  final HierarchyTab selected;
  final String treeLabel;
  final String listLabel;
  final String expandAllLabel;
  final String collapseAllLabel;
  final ValueChanged<HierarchyTab> onSelected;
  final VoidCallback onExpandAll;
  final VoidCallback onCollapseAll;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilterPill(
          label: treeLabel,
          selected: selected == HierarchyTab.tree,
          onTap: () => onSelected(HierarchyTab.tree),
        ),
        FilterPill(
          label: listLabel,
          selected: selected == HierarchyTab.list,
          onTap: () => onSelected(HierarchyTab.list),
        ),
        if (selected == HierarchyTab.tree) ...[
          NexusButton(label: expandAllLabel, type: NexusButtonType.text, fullWidth: false, onPressed: onExpandAll),
          NexusButton(label: collapseAllLabel, type: NexusButtonType.text, fullWidth: false, onPressed: onCollapseAll),
        ],
      ],
    );
  }
}
