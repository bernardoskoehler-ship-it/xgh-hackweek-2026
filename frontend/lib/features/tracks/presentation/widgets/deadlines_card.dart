import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/date_block.dart';
import '../../domain/deadline.dart';

/// Cartão "Próximos prazos": bloco de data, nome em negrito e tipo.
class DeadlinesCard extends StatelessWidget {
  const DeadlinesCard({super.key, required this.title, required this.deadlines});

  final String title;
  final List<Deadline> deadlines;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg - AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(title, style: AppTextStyles.subtitle),
          for (final deadline in deadlines)
            Row(
              spacing: AppSpacing.sm + AppSpacing.xs,
              children: [
                DateBlock(date: deadline.day, caption: deadline.month),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(deadline.title, style: AppTextStyles.label),
                      Text(deadline.detail, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
