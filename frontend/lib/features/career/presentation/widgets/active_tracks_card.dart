import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/progress_bar.dart';
import '../../../../widgets/text_link.dart';
import '../../domain/track_progress.dart';
import 'card_title.dart';

/// Cartão "Trilhas em andamento": barras de progresso e o link para todas.
class ActiveTracksCard extends StatelessWidget {
  const ActiveTracksCard({
    super.key,
    required this.title,
    required this.tracks,
    required this.emptyLabel,
    required this.linkLabel,
    required this.onSeeAll,
  });

  final String title;
  final List<TrackProgress> tracks;
  final String emptyLabel;
  final String linkLabel;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg - AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          CardTitle(title: title),
          if (tracks.isEmpty) Text(emptyLabel, style: AppTextStyles.body),
          for (final track in tracks) ProgressBar(label: track.title, value: track.fraction),
          TextLink(label: linkLabel, onPressed: onSeeAll),
        ],
      ),
    );
  }
}
