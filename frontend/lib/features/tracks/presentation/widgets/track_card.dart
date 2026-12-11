import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../../../widgets/progress_bar.dart';
import '../../domain/track_item.dart';

/// Cartão de uma trilha: faixa colorida (ícone + tipo), título, descrição,
/// módulos · horas · nível, progresso e o botão conforme o andamento.
class TrackCard extends StatelessWidget {
  const TrackCard({
    super.key,
    required this.track,
    required this.modulesLabel,
    required this.progressLabel,
    required this.completedLabel,
    required this.startLabel,
    required this.continueLabel,
    required this.certificateLabel,
    required this.isLoading,
    required this.onStart,
    required this.onContinue,
    required this.onCertificate,
  });

  final TrackItem track;

  /// "8 módulos", já com o número.
  final String modulesLabel;
  final String progressLabel;
  final String completedLabel;
  final String startLabel;
  final String continueLabel;
  final String certificateLabel;
  final bool isLoading;
  final VoidCallback onStart;
  final VoidCallback onContinue;
  final VoidCallback onCertificate;

  @override
  Widget build(BuildContext context) {
    final kind = track.kind;
    // Raio interno = raio do card menos a borda de 1 px
    const innerRadius = Radius.circular(AppRadius.lg - 1);

    return NexusCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: innerRadius),
            child: ColoredBox(
              color: kind.background,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(track.icon.icon, color: kind.foreground),
                    const Spacer(),
                    CategoryTag(label: kind.label, background: AppColors.surface, foreground: kind.foreground),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(track.title, style: AppTextStyles.itemTitle),
                  const SizedBox(height: AppSpacing.xs),
                  Text(track.description, style: AppTextStyles.body),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    [modulesLabel, track.duration, track.level].join('  ·  '),
                    style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
                  ),
                  // Empurra progresso e botão para o rodapé
                  const Spacer(),
                  const SizedBox(height: AppSpacing.md),
                  ProgressBar(
                    label: track.isCompleted ? completedLabel : progressLabel,
                    value: track.fraction,
                    color: track.isCompleted ? AppColors.success : AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _button(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 100%: certificado; em andamento: continuar; 0%: iniciar
  Widget _button() {
    if (track.isCompleted) {
      return NexusButton(
        label: certificateLabel,
        type: NexusButtonType.secondary,
        radius: AppRadius.md,
        onPressed: onCertificate,
      );
    }
    if (track.isInProgress) {
      return NexusButton(label: continueLabel, radius: AppRadius.md, isLoading: isLoading, onPressed: onContinue);
    }
    return NexusButton(
      label: startLabel,
      type: NexusButtonType.secondary,
      radius: AppRadius.md,
      isLoading: isLoading,
      onPressed: onStart,
    );
  }
}
