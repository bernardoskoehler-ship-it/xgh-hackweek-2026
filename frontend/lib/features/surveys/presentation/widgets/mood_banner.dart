import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/mood_pill.dart';
import '../../domain/mood_option.dart';
import 'smiley_illustration.dart';

/// Faixa navy "Como você está hoje?" com um botão por humor.
/// Os botões quebram de linha quando não cabem.
class MoodBanner extends StatelessWidget {
  const MoodBanner({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String title;
  final List<MoodOption> options;
  final MoodOption? selected;
  final ValueChanged<MoodOption> onSelected;

  /// Abaixo desta largura a carinha é escondida.
  static const _illustrationMinWidth = 520.0;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      color: AppColors.navy,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bannerTitle.copyWith(color: AppColors.surface)),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm + AppSpacing.xs,
                    runSpacing: AppSpacing.sm + AppSpacing.xs,
                    children: [
                      for (final option in options)
                        MoodPill(
                          label: option.label,
                          selected: option == selected,
                          onTap: () => onSelected(option),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (constraints.maxWidth >= _illustrationMinWidth) ...[
              const SizedBox(width: AppSpacing.lg),
              const SmileyIllustration(),
              const SizedBox(width: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}
