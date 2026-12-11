import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/responsive_grid.dart';

/// Dado de um cartão de resumo: rótulo, valor em destaque e complemento.
typedef SummaryItem = ({String label, String value, String detail});

/// Linha de cartões de resumo, em [columns] colunas.
class SummaryRow extends StatelessWidget {
  const SummaryRow({super.key, required this.items, required this.columns});

  final List<SummaryItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return ResponsiveGrid(
      columns: columns,
      items: [for (final item in items) GridItem(child: _SummaryCard(item: item))],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.item});

  final SummaryItem item;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.label, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.xs),
          // Valor e complemento na mesma linha; quebram se faltar espaço
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(item.value, style: AppTextStyles.headline),
              Text(item.detail, style: AppTextStyles.body),
            ],
          ),
        ],
      ),
    );
  }
}
