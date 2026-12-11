import 'package:flutter/material.dart';

import '../../domain/culture_data.dart';
import '../../../../widgets/list_card.dart';

/// Card "Primeiros 90 dias": marcos do período.
class FirstDaysCard extends StatelessWidget {
  const FirstDaysCard({super.key, required this.section});

  final CultureSection<MilestoneItem> section;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: section.title,
      entries: [for (final i in section.items) (label: i.label, value: i.description)],
    );
  }
}
