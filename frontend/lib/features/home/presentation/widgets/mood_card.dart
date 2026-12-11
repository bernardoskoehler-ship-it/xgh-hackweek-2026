import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/value_chip.dart';

/// Card "Como você está hoje?" com um chip por humor.
class MoodCard extends StatelessWidget {
  const MoodCard({super.key, required this.moods, required this.selected, required this.onSelected});

  final List<String> moods;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Como você está hoje?', style: AppTextStyles.subtitle),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final mood in moods)
                ValueChip(label: mood, selected: mood == selected, onTap: () => onSelected(mood)),
            ],
          ),
        ],
      ),
    );
  }
}
