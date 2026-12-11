import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/progress_bar.dart';
import '../../../../widgets/responsive_grid.dart';
import '../../domain/next_level_requirement.dart';

/// Caixa "Para chegar a ...": metas do próximo nível em [columns] colunas,
/// cada uma com texto, porcentagem e barra.
class NextLevelCard extends StatelessWidget {
  const NextLevelCard({super.key, required this.title, required this.requirements, this.columns = 2});

  final String title;
  final List<NextLevelRequirement> requirements;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.md),
          ResponsiveGrid(
            columns: columns,
            spacing: AppSpacing.md,
            stretchLastRow: false,
            items: [
              for (final r in requirements) GridItem(child: ProgressBar(label: r.title, value: r.fraction)),
            ],
          ),
        ],
      ),
    );
  }
}
