import 'package:flutter/material.dart';

import '../../domain/home_summary.dart';
import '../../../../widgets/list_card.dart';

/// Card "Aniversários e chegadas".
class BirthdaysCard extends StatelessWidget {
  const BirthdaysCard({super.key, required this.items});

  final List<BirthdayItem> items;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: 'Aniversários e chegadas',
      entries: [for (final i in items) (label: i.name, value: i.occasion)],
    );
  }
}
