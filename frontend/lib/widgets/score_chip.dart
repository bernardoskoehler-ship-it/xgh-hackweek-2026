import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Chip quadrado com uma nota (ex.: 1 a 5). Selecionado fica azul com texto
/// branco. Sem [onTap] fica desabilitado.
class ScoreChip extends StatelessWidget {
  const ScoreChip({super.key, required this.score, required this.selected, this.onTap});

  final int score;
  final bool selected;
  final VoidCallback? onTap;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      selected: selected,
      button: true,
      enabled: onTap != null,
      child: Material(
        color: selected ? AppColors.primary : AppColors.primaryLight,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: Text(
                '$score',
                style: AppTextStyles.button.copyWith(
                  color: selected ? AppColors.surface : AppColors.primaryDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
