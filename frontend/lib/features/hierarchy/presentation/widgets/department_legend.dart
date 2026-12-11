import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/dashed_border_box.dart';
import '../../domain/department.dart';

/// Legenda: um quadradinho por time e a vaga aberta com borda tracejada.
class DepartmentLegend extends StatelessWidget {
  const DepartmentLegend({super.key, required this.departments, required this.openPositionLabel});

  final List<Department> departments;
  final String openPositionLabel;

  static const _swatch = 12.0;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        for (final d in departments)
          _item(
            DecoratedBox(
              decoration: BoxDecoration(
                color: d.background,
                border: Border.all(color: d.foreground),
                borderRadius: BorderRadius.circular(AppRadius.sm / 2),
              ),
              child: const SizedBox.square(dimension: _swatch),
            ),
            d.label,
          ),
        _item(
          const DashedBorderBox(radius: AppRadius.sm / 2, child: SizedBox.square(dimension: _swatch)),
          openPositionLabel,
        ),
      ],
    );
  }

  Widget _item(Widget swatch, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [swatch, const SizedBox(width: AppSpacing.sm), Text(label, style: AppTextStyles.body)],
      );
}
