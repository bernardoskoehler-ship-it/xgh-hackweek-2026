import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Título, subtítulo e busca. Em telas largas a busca fica à direita;
/// nas estreitas, desce para a linha de baixo.
class TracksHeader extends StatelessWidget {
  const TracksHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.searchHint,
    required this.onSearch,
  });

  final String title;
  final String subtitle;
  final String searchHint;
  final ValueChanged<String> onSearch;

  static const _wideMin = 640.0;
  static const _searchWidth = 240.0;

  @override
  Widget build(BuildContext context) {
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.xs),
        Text(subtitle, style: AppTextStyles.body),
      ],
    );
    final search = NexusTextFormField(hint: searchHint, prefixIcon: Icons.search, onChanged: onSearch);

    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= _wideMin
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [Expanded(child: titles), SizedBox(width: _searchWidth, child: search)],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [titles, search],
            ),
    );
  }
}
