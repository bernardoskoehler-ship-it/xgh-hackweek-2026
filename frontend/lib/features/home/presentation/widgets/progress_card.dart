import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/progress_bar.dart';
import '../../../../widgets/text_link.dart';

/// Card de progresso (usado em Onboarding e Minha trilha).
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.title,
    required this.label,
    required this.value,
    required this.nextStep,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String label;
  final double value;
  final String nextStep;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.subtitle),
          const SizedBox(height: AppSpacing.md),
          ProgressBar(label: label, value: value),
          const SizedBox(height: AppSpacing.md),
          Text(nextStep, style: AppTextStyles.body),
          Align(
            alignment: Alignment.centerLeft,
            child: TextLink(label: actionLabel, onPressed: onAction),
          ),
        ],
      ),
    );
  }
}
