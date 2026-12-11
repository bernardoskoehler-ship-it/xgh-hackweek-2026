import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../../../widgets/timeline.dart';
import '../../domain/career_step.dart';
import 'card_title.dart';

/// Cartão "Caminho de carreira": linha do tempo das etapas (horizontal ou
/// [vertical]) e, abaixo, o [footer] (ex.: metas para o próximo nível).
class CareerPathCard extends StatelessWidget {
  const CareerPathCard({
    super.key,
    required this.title,
    required this.trailing,
    required this.steps,
    required this.onStepTap,
    this.vertical = false,
    this.footer,
  });

  final String title;
  final String trailing;
  final List<CareerStep> steps;
  final ValueChanged<CareerStep> onStepTap;
  final bool vertical;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(title: title, trailing: trailing),
          const SizedBox(height: AppSpacing.lg),
          Timeline(
            vertical: vertical,
            onTap: (i) => onStepTap(steps[i]),
            entries: [
              for (final step in steps)
                TimelineEntry(
                  title: step.role,
                  subtitle: step.period,
                  marker: (color: step.state.markerColor, filled: true, ring: step.state.ring),
                  badge: CategoryTag(
                    label: step.state.label,
                    background: step.state.background,
                    foreground: step.state.foreground,
                  ),
                ),
            ],
          ),
          if (footer != null) ...[const SizedBox(height: AppSpacing.lg), footer!],
        ],
      ),
    );
  }
}
