import 'package:flutter/material.dart';

import '../../domain/home_summary.dart';
import '../../../../widgets/list_card.dart';

/// Card "Agenda da semana".
class AgendaCard extends StatelessWidget {
  const AgendaCard({super.key, required this.items});

  final List<AgendaItem> items;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: 'Agenda da semana',
      entries: [for (final i in items) (label: i.title, value: i.when)],
    );
  }
}
