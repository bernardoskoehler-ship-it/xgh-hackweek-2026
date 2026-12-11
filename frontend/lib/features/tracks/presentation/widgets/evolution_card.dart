import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/circular_progress_chart.dart';

/// Cartão "Minha evolução": gráfico circular, texto, meta do ano e, abaixo
/// de um divisor, o [footer] (ex.: as competências).
class EvolutionCard extends StatelessWidget {
  const EvolutionCard({
    super.key,
    required this.title,
    required this.value,
    required this.text,
    required this.goal,
    this.footer,
  });

  final String title;

  /// Progresso geral de 0.0 a 1.0.
  final double value;
  final String text;
  final String goal;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg - AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.subtitle),
          const SizedBox(height: AppSpacing.md),
          Row(
            spacing: AppSpacing.md,
            children: [
              CircularProgressChart(value: value),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(text, style: AppTextStyles.body),
                    Text(goal, style: AppTextStyles.label),
                  ],
                ),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}
