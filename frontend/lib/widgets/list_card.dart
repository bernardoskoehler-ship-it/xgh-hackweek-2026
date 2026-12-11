import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';
import 'label_value_row.dart';

/// Par texto/valor exibido por [ListCard].
typedef ListEntry = ({String label, String value});

/// Card com título e lista de linhas texto/valor; [footer] opcional (ex.: link).
/// Com [onEntryTap] as linhas ficam clicáveis e recebem o índice tocado.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.title, required this.entries, this.footer, this.onEntryTap});

  final String title;
  final List<ListEntry> entries;
  final Widget? footer;
  final ValueChanged<int>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.subtitle),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < entries.length; i++)
            LabelValueRow(
              label: entries[i].label,
              value: entries[i].value,
              onTap: onEntryTap == null ? null : () => onEntryTap!(i),
            ),
          ?footer,
        ],
      ),
    );
  }
}
