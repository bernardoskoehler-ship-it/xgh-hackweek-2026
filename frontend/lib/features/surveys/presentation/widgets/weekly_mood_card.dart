import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/progress_bar.dart';
import '../../domain/mood_distribution.dart';

/// Card "Humor da semana (RH)": uma barra por humor.
class WeeklyMoodCard extends StatelessWidget {
  const WeeklyMoodCard({super.key, required this.title, required this.distribution});

  final String title;
  final List<MoodDistribution> distribution;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.subtitle),
          for (final item in distribution) ...[
            const SizedBox(height: AppSpacing.md),
            ProgressBar(label: item.mood.label, value: item.value),
          ],
        ],
      ),
    );
  }
}
