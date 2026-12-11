import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Barra de progresso com rótulo à esquerda e porcentagem à direita.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.label, required this.value, this.color = AppColors.primary});

  final String label;

  /// Cor da parte preenchida (ex.: verde quando concluída).
  final Color color;

  /// Progresso de 0.0 a 1.0.
  final double value;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final percent = '${(clamped * 100).round()}%';

    return Semantics(
      label: label,
      value: percent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: AppTextStyles.body.copyWith(color: AppColors.textPrimary))),
              Text(percent, style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: AppSpacing.sm,
              color: color,
              backgroundColor: AppColors.primaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
