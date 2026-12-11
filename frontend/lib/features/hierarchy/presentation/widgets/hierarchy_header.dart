import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Título, subtítulo, busca e botões. Em telas largas fica tudo numa linha;
/// nas menores, a busca e os botões descem para linhas próprias.
class HierarchyHeader extends StatelessWidget {
  const HierarchyHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.searchHint,
    required this.exportLabel,
    required this.editLabel,
    required this.onSearch,
    required this.onExport,
    required this.onEdit,
  });

  final String title;
  final String subtitle;
  final String searchHint;
  final String exportLabel;
  final String editLabel;
  final ValueChanged<String> onSearch;
  final VoidCallback onExport;
  final VoidCallback onEdit;

  static const _wideMin = 900.0;
  static const _searchWidth = 260.0;

  @override
  Widget build(BuildContext context) {
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle, style: AppTextStyles.body),
      ],
    );
    final search = NexusTextFormField(
      hint: searchHint,
      prefixIcon: Icons.search,
      onChanged: onSearch,
    );
    final buttons = [
      NexusButton(label: exportLabel, type: NexusButtonType.secondary, fullWidth: false, radius: AppRadius.md, onPressed: onExport),
      NexusButton(label: editLabel, fullWidth: false, radius: AppRadius.md, onPressed: onEdit),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _wideMin) {
          return Row(
            spacing: AppSpacing.sm + AppSpacing.xs,
            children: [
              Expanded(child: titles),
              SizedBox(width: _searchWidth, child: search),
              ...buttons,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm + AppSpacing.xs,
          children: [
            titles,
            search,
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: buttons),
          ],
        );
      },
    );
  }
}
