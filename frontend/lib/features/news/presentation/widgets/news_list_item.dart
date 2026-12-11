import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../domain/news_thumbnail.dart';
import 'news_thumbnail_art.dart';

/// Item do feed: miniatura, categoria, título e "resumo · quando".
/// Com [stacked] a miniatura fica acima do texto (telas estreitas).
class NewsListItem extends StatelessWidget {
  const NewsListItem({
    super.key,
    required this.category,
    required this.title,
    required this.summary,
    required this.when,
    required this.thumbnail,
    required this.onTap,
    this.stacked = false,
  });

  final String category;
  final String title;
  final String summary;
  final String when;
  final NewsThumbnail thumbnail;
  final VoidCallback onTap;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final art = NewsThumbnailArt(thumbnail: thumbnail);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryTag(label: category),
        const SizedBox(height: AppSpacing.sm),
        Text(title, style: AppTextStyles.itemTitle),
        const SizedBox(height: AppSpacing.xs),
        Text('$summary · $when', style: AppTextStyles.body),
      ],
    );

    return Semantics(
      button: true,
      child: NexusCard(
        onTap: onTap,
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [art, const SizedBox(height: AppSpacing.md), text],
              )
            : Row(children: [art, const SizedBox(width: AppSpacing.lg), Expanded(child: text)]),
      ),
    );
  }
}
