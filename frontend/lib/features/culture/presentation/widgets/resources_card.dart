import 'package:flutter/material.dart';

import '../../domain/culture_data.dart';
import '../../../../widgets/list_card.dart';

/// Card "Materiais de apoio": cada linha abre o material.
class ResourcesCard extends StatelessWidget {
  const ResourcesCard({super.key, required this.section, required this.onOpen});

  final CultureSection<ResourceItem> section;
  final ValueChanged<ResourceItem> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: section.title,
      entries: [for (final i in section.items) (label: i.title, value: i.actionLabel)],
      onEntryTap: (index) => onOpen(section.items[index]),
    );
  }
}
