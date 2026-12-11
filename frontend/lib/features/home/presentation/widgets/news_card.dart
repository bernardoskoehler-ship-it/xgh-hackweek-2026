import 'package:flutter/material.dart';

import '../../domain/home_summary.dart';
import '../../../../widgets/list_card.dart';
import '../../../../widgets/text_link.dart';

/// Card "Últimas notícias" com link "Ver todas".
class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.items, required this.onSeeAll});

  final List<NewsItem> items;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: 'Últimas notícias',
      entries: [for (final i in items) (label: i.title, value: i.date)],
      footer: Align(
        alignment: Alignment.centerLeft,
        child: TextLink(label: 'Ver todas', onPressed: onSeeAll),
      ),
    );
  }
}
