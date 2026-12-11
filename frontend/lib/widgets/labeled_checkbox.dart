import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Caixa de seleção com rótulo; a linha inteira é clicável.
class LabeledCheckbox extends StatelessWidget {
  const LabeledCheckbox({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Checkbox(
                value: value,
                activeColor: AppColors.primary,
                onChanged: (checked) => onChanged(checked ?? false),
              ),
              Flexible(child: Text(label, style: AppTextStyles.body.copyWith(color: AppColors.textPrimary))),
            ],
          ),
        ),
      ),
    );
  }
}
