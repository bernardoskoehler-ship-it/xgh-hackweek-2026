import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/filter_pill.dart';
import '../../domain/news_category.dart';

/// Linha de filtros em pílula, montada a partir de [categories].
/// Rola na horizontal quando não cabe na largura.
class CategoryFilters extends StatelessWidget {
  const CategoryFilters({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<NewsCategory> categories;
  final NewsCategory selected;
  final ValueChanged<NewsCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.sm + AppSpacing.xs,
        children: [
          for (final category in categories)
            FilterPill(
              label: category.label,
              selected: category == selected,
              onTap: () => onSelected(category),
            ),
        ],
      ),
    );
  }
}
