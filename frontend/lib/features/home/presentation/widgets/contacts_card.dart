import 'package:flutter/material.dart';

import '../../domain/home_summary.dart';
import '../../../../widgets/list_card.dart';

/// Card "A quem recorrer".
class ContactsCard extends StatelessWidget {
  const ContactsCard({super.key, required this.items});

  final List<ContactItem> items;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: 'A quem recorrer',
      entries: [for (final i in items) (label: i.name, value: i.role)],
    );
  }
}
