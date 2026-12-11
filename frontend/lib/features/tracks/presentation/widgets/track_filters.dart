import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/filter_pill.dart';
import '../../domain/track_filter.dart';

/// Pílulas de filtro (uma por item de [filters]). Com [scrollable], rolam
/// na horizontal (celular); senão, ficam num grupo branco que quebra linha.
class TrackFilters extends StatelessWidget {
  const TrackFilters({
    super.key,
    required this.selected,
    required this.onSelected,
    this.filters = TrackFilter.values,
    this.scrollable = false,
  });

  final TrackFilter selected;
  final ValueChanged<TrackFilter> onSelected;
  final List<TrackFilter> filters;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final pills = [
      for (final filter in filters)
        FilterPill(label: filter.label, selected: filter == selected, onTap: () => onSelected(filter)),
    ];

    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(spacing: AppSpacing.xs, children: pills),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.border),
        ),
        child: Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: pills),
      ),
    );
  }
}
