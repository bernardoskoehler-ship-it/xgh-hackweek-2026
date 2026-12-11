import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Link de texto azul sublinhado, alinhado à esquerda.
class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: EdgeInsets.zero,
        minimumSize: const Size(44, 44),
        alignment: Alignment.centerLeft,
      ),
      child: Text(
        label,
        style: AppTextStyles.body.copyWith(
          color: AppColors.primary,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.primary,
        ),
      ),
    );
  }
}
