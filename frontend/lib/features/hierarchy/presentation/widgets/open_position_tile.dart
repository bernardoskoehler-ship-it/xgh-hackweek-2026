import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/dashed_border_box.dart';

/// Vaga aberta: borda tracejada, "+" em círculo, o texto "Vaga aberta" e o cargo.
class OpenPositionTile extends StatelessWidget {
  const OpenPositionTile({super.key, required this.label, required this.role, required this.onTap});

  final String label;
  final String role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      button: true,
      child: DashedBorderBox(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + AppSpacing.xs, vertical: AppSpacing.sm),
              child: Row(
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                    child: SizedBox.square(dimension: 36, child: Icon(Icons.add, color: AppColors.primary)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: AppTextStyles.button.copyWith(color: AppColors.textPrimary)),
                        Text(role, style: AppTextStyles.body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
