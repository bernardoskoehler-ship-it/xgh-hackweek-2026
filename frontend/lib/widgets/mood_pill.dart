import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Botão em pílula para fundos escuros: branco com texto navy em negrito.
/// Selecionado ganha borda amarela. Altura mínima de 44.
class MoodPill extends StatelessWidget {
  const MoodPill({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(
      side: selected
          ? const BorderSide(color: AppColors.accent, width: 3)
          : const BorderSide(color: AppColors.surface),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: AppColors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Center(
                widthFactor: 1,
                child: Text(label, style: AppTextStyles.button.copyWith(color: AppColors.navy)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
