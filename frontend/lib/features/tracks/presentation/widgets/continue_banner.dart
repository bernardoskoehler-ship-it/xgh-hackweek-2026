import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Faixa azul "Continue de onde parou": trilha em andamento, módulo atual,
/// barra de progresso e botão branco. Estreita: o botão desce.
class ContinueBanner extends StatelessWidget {
  const ContinueBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.detail,
    required this.value,
    required this.buttonLabel,
    required this.isLoading,
    required this.onContinue,
  });

  final String eyebrow;
  final String title;
  final String detail;

  /// Progresso de 0.0 a 1.0.
  final double value;
  final String buttonLabel;
  final bool isLoading;
  final VoidCallback onContinue;

  static const _wideMin = 560.0;
  static const _barMaxWidth = 360.0;

  @override
  Widget build(BuildContext context) {
    const onBlue = AppColors.surface;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: AppTextStyles.label.copyWith(color: onBlue)),
        const SizedBox(height: AppSpacing.xs),
        Text(title, style: AppTextStyles.bannerTitle.copyWith(color: onBlue)),
        const SizedBox(height: AppSpacing.xs),
        Text(detail, style: AppTextStyles.body.copyWith(color: onBlue)),
        const SizedBox(height: AppSpacing.md),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _barMaxWidth),
          child: Semantics(
            value: '${(value.clamp(0.0, 1.0) * 100).round()}%',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                minHeight: AppSpacing.xs + AppSpacing.xs / 2,
                color: onBlue,
                backgroundColor: onBlue.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
      ],
    );
    final button = NexusButton(
      label: buttonLabel,
      type: NexusButtonType.light,
      fullWidth: false,
      radius: AppRadius.md,
      isLoading: isLoading,
      onPressed: onContinue,
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= _wideMin
            ? Row(spacing: AppSpacing.lg, children: [Expanded(child: texts), button])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [texts, button],
              ),
      ),
    );
  }
}
