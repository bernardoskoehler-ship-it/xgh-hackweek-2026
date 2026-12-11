import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../domain/pdi_goal.dart';
import 'card_title.dart';

/// Cartão "Plano de desenvolvimento (PDI)": uma linha por meta (título,
/// prazo e observação) com a etiqueta de status. Tocar abre a edição.
class PdiCard extends StatelessWidget {
  const PdiCard({
    super.key,
    required this.title,
    required this.trailing,
    required this.goals,
    required this.deadlineText,
    required this.onGoalTap,
  });

  final String title;
  final String trailing;
  final List<PdiGoal> goals;

  /// Monta "Prazo: mar/2026" a partir da data.
  final String Function(String date) deadlineText;
  final ValueChanged<PdiGoal> onGoalTap;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(title: title, trailing: trailing),
          const SizedBox(height: AppSpacing.sm),
          for (final goal in goals) ...[
            const Divider(height: 1, color: AppColors.border),
            Semantics(
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => onGoalTap(goal),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + AppSpacing.xs),
                  child: Row(
                    spacing: AppSpacing.md,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(goal.title, style: AppTextStyles.label),
                            Text(
                              [deadlineText(goal.deadline), ?goal.note].join(' · '),
                              style: AppTextStyles.body,
                            ),
                          ],
                        ),
                      ),
                      CategoryTag(
                        label: goal.status.label,
                        background: goal.status.background,
                        foreground: goal.status.foreground,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
