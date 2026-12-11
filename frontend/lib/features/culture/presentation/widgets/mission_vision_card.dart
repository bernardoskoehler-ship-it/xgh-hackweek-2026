import 'package:flutter/material.dart';

import '../../domain/culture_data.dart';
import '../../../../widgets/list_card.dart';

/// Card "Missão e visão": rótulo e frase curta.
class MissionVisionCard extends StatelessWidget {
  const MissionVisionCard({super.key, required this.section});

  final CultureSection<StatementItem> section;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: section.title,
      entries: [for (final i in section.items) (label: i.label, value: i.text)],
    );
  }
}
