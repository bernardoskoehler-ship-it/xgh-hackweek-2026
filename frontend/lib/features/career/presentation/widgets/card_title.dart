import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Título de cartão com um rótulo opcional à direita (quebra linha se faltar espaço).
class CardTitle extends StatelessWidget {
  const CardTitle({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        Text(title, style: AppTextStyles.subtitle),
        if (trailing != null) Text(trailing!, style: AppTextStyles.body),
      ],
    );
  }
}
