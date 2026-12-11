import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Etiqueta pequena em pílula (categoria, time, "Destaque"...).
/// Cores padrão: azul-claro com texto azul escuro.
class CategoryTag extends StatelessWidget {
  const CategoryTag({
    super.key,
    required this.label,
    this.background = AppColors.primaryLight,
    this.foreground = AppColors.primaryDark,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md - AppSpacing.xs, vertical: AppSpacing.xs),
        child: Text(label, style: AppTextStyles.label.copyWith(color: foreground)),
      ),
    );
  }
}
