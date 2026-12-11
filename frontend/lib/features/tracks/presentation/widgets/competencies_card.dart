import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/progress_bar.dart';
import '../../domain/competency.dart';

/// Seção "Competências": uma barra por competência. Vai dentro do cartão
/// "Minha evolução" (por isso não tem moldura própria).
class CompetenciesSection extends StatelessWidget {
  const CompetenciesSection({super.key, required this.title, required this.competencies});

  final String title;
  final List<Competency> competencies;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm + AppSpacing.xs,
      children: [
        Text(title, style: AppTextStyles.label),
        for (final competency in competencies) ProgressBar(label: competency.name, value: competency.fraction),
      ],
    );
  }
}
