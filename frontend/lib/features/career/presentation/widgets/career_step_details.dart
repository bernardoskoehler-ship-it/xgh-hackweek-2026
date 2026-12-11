import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../domain/career_step.dart';

/// Conteúdo do bottom sheet de uma etapa: cargo, período e estado.
class CareerStepDetails extends StatelessWidget {
  const CareerStepDetails({super.key, required this.step});

  final CareerStep step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        Text(step.role, style: AppTextStyles.subtitle),
        Text(step.period, style: AppTextStyles.body),
        CategoryTag(label: step.state.label, background: step.state.background, foreground: step.state.foreground),
      ],
    );
  }
}
