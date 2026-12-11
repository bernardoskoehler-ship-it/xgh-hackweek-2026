import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Chip em formato de pílula (humor, valores...). Selecionado fica azul com
/// texto branco. Sem [onTap] é só informativo: sem hover nem cursor de clique.
class ValueChip extends StatelessWidget {
  const ValueChip({super.key, required this.label, this.selected = false, this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
    );
    return Semantics(
      selected: onTap == null ? null : selected,
      button: onTap != null,
      child: Material(
        color: selected ? AppColors.primary : AppColors.primaryLight,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    color: selected ? AppColors.surface : AppColors.primaryDark,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
