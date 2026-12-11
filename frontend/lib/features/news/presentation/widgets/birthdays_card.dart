import 'package:flutter/material.dart';

import '../../../../widgets/list_card.dart';
import '../../domain/birthday_item.dart';

/// Card "Aniversariantes da empresa": nome e detalhe.
class BirthdaysCard extends StatelessWidget {
  const BirthdaysCard({super.key, required this.title, required this.birthdays});

  final String title;
  final List<BirthdayItem> birthdays;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: title,
      entries: [for (final b in birthdays) (label: b.name, value: b.detail)],
    );
  }
}
