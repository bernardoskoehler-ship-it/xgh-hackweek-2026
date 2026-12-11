import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/person_avatar.dart';
import '../../domain/received_feedback.dart';
import 'card_title.dart';

/// Cartão "Feedbacks recebidos": avatar, nome em negrito e o texto.
class FeedbacksCard extends StatelessWidget {
  const FeedbacksCard({super.key, required this.title, required this.feedbacks});

  final String title;
  final List<ReceivedFeedback> feedbacks;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg - AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          CardTitle(title: title),
          for (final f in feedbacks)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm + AppSpacing.xs,
              children: [
                PersonAvatar(
                  initials: f.author.initials,
                  photoUrl: f.author.photoUrl,
                  background: f.author.department.background,
                  foreground: f.author.department.foreground,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.author.name, style: AppTextStyles.label),
                      Text(f.text, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
