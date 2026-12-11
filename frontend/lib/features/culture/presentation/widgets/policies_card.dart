import 'package:flutter/material.dart';

import '../../domain/culture_data.dart';
import '../../../../widgets/list_card.dart';

/// Card "Políticas": cada linha abre o documento.
class PoliciesCard extends StatelessWidget {
  const PoliciesCard({super.key, required this.section, required this.onOpen});

  final CultureSection<PolicyItem> section;
  final ValueChanged<PolicyItem> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: section.title,
      entries: [for (final i in section.items) (label: i.title, value: i.format)],
      onEntryTap: (index) => onOpen(section.items[index]),
    );
  }
}
