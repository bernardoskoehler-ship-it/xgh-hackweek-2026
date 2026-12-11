import 'package:flutter/material.dart';

import '../../domain/culture_data.dart';
import '../../../../widgets/list_card.dart';

/// Card "A quem recorrer": assunto e a área responsável.
class CultureContactsCard extends StatelessWidget {
  const CultureContactsCard({super.key, required this.section});

  final CultureSection<ContactItem> section;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: section.title,
      entries: [for (final i in section.items) (label: i.subject, value: i.owner)],
    );
  }
}
