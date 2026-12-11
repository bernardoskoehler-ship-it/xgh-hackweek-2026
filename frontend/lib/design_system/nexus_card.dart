import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_styles.dart';

class NexusCard extends StatelessWidget {
  const NexusCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color = AppColors.surface,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// Fundo do card; em fundos coloridos a borda some.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: color == AppColors.surface ? AppColors.border : color),
          ),
          child: child,
        ),
      ),
    );
  }
}
