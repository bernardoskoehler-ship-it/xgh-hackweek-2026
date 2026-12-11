import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import 'mentoring_illustration.dart';

/// Destaque do mural: card navy com etiqueta, título, resumo e botão.
class FeaturedNewsCard extends StatelessWidget {
  const FeaturedNewsCard({
    super.key,
    required this.tag,
    required this.title,
    required this.summary,
    required this.actionLabel,
    required this.onRead,
  });

  final String tag;
  final String title;
  final String summary;
  final String actionLabel;
  final VoidCallback onRead;

  /// Abaixo desta largura a ilustração é escondida.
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
                  CategoryTag(label: tag),
                  const SizedBox(height: AppSpacing.sm),
                  Text(title, style: AppTextStyles.headline.copyWith(color: AppColors.surface)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(summary, style: AppTextStyles.body.copyWith(color: AppColors.surface)),
                  const SizedBox(height: AppSpacing.md),
                  NexusButton(
                    label: actionLabel,
                    type: NexusButtonType.accent,
                    fullWidth: false,
                    onPressed: onRead,
                  ),
                ],
              ),
            ),
            if (constraints.maxWidth >= _illustrationMinWidth) ...[
              const SizedBox(width: AppSpacing.lg),
              const MentoringIllustration(),
              const SizedBox(width: AppSpacing.lg),
            ],
          ],
        ),
      ),
    );
  }
}
