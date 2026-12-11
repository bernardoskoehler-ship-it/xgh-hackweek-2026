import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/progress_bar.dart';
import '../../domain/competency.dart';
import 'card_title.dart';

/// Cartão "Competências": uma barra por competência.
class CompetenciesCard extends StatelessWidget {
  const CompetenciesCard({super.key, required this.title, required this.competencies});

  final String title;
  final List<Competency> competencies;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg - AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          CardTitle(title: title),
          for (final c in competencies) ProgressBar(label: c.name, value: c.fraction),
        ],
      ),
    );
  }
}
