import 'package:flutter/material.dart';

import '../../domain/home_summary.dart';
import '../../../../widgets/list_card.dart';

/// Card "Pendências".
class PendingCard extends StatelessWidget {
  const PendingCard({super.key, required this.items});

  final List<PendingItem> items;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: 'Pendências',
      entries: [for (final i in items) (label: i.title, value: i.detail)],
    );
  }
}
