import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import 'open_book_illustration.dart';

/// Cabeçalho da página: título, subtítulo e ilustração do livro.
class CultureHeader extends StatelessWidget {
  const CultureHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  /// Abaixo desta largura a ilustração é escondida.
  static const _illustrationMinWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.sm),
                  Text(subtitle, style: AppTextStyles.body),
                ],
              ),
            ),
            if (constraints.maxWidth >= _illustrationMinWidth) ...[
              const SizedBox(width: AppSpacing.md),
              const OpenBookIllustration(),
            ],
          ],
        ),
      ),
    );
  }
}
