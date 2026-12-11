import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Linha de lista: divisor fino em cima, texto à esquerda e valor à direita.
/// Com [onTap] a linha vira clicável (hover, foco e cursor de clique).
class LabelValueRow extends StatelessWidget {
  const LabelValueRow({super.key, required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Flexible: em cards estreitos o valor quebra linha em vez de estourar
          Flexible(child: Text(value, style: AppTextStyles.body, textAlign: TextAlign.end)),
        ],
      ),
    );

    if (onTap != null) {
      row = Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: row,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, thickness: 1, color: AppColors.border),
        row,
      ],
    );
  }
}
