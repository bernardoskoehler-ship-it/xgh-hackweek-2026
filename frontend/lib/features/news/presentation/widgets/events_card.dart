import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/date_block.dart';
import '../../domain/event_item.dart';

/// Card "Próximos eventos": bloco de data, nome e local.
class EventsCard extends StatelessWidget {
  const EventsCard({super.key, required this.title, required this.events});

  final String title;
  final List<EventItem> events;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTextStyles.subtitle),
          for (final event in events) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                DateBlock(date: event.date),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.title, style: AppTextStyles.button.copyWith(color: AppColors.textPrimary)),
                      Text(event.location, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
