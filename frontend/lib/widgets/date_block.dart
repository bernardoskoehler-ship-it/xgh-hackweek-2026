import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Bloco de data em fundo azul-claro. Só [date]: texto numa linha
/// (ex.: 12/12). Com [caption]: dia em cima e mês abreviado embaixo.
class DateBlock extends StatelessWidget {
  const DateBlock({super.key, required this.date, this.caption});

  final String date;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final compact = caption != null;
    return Container(
      constraints: compact
          ? const BoxConstraints(minWidth: 48, minHeight: 48)
          : const BoxConstraints(minWidth: 72, minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + AppSpacing.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: compact
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(date, style: AppTextStyles.subtitle.copyWith(color: AppColors.primaryDark)),
                Text(caption!, style: AppTextStyles.label.copyWith(color: AppColors.textSecondary)),
              ],
            )
          : Text(date, style: AppTextStyles.button.copyWith(color: AppColors.primaryDark)),
    );
  }
}
