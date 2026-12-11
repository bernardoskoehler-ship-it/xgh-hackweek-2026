import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../../../widgets/highlighted_text.dart';
import '../../domain/hierarchy_data.dart';
import '../../../../widgets/person_avatar.dart';

/// Aba Lista: uma linha por pessoa (avatar, nome, cargo, time e e-mail) e
/// as vagas no fim. Em telas estreitas os dados ficam empilhados.
class HierarchyListView extends StatelessWidget {
  const HierarchyListView({
    super.key,
    required this.people,
    required this.positions,
    required this.selectedId,
    required this.query,
    required this.openPositionLabel,
    required this.onSelect,
    required this.onOpenPosition,
  });

  final List<OrgPerson> people;
  final List<OpenPosition> positions;
  final String? selectedId;
  final String query;
  final String openPositionLabel;
  final ValueChanged<OrgPerson> onSelect;
  final ValueChanged<OpenPosition> onOpenPosition;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final person in people)
          _Row(
            selected: person.id == selectedId,
            onTap: () => onSelect(person),
            leading: PersonAvatar(
              initials: person.initials,
              photoUrl: person.photoUrl,
              background: person.department.background,
              foreground: person.department.foreground,
            ),
            title: HighlightedText(
              text: person.name,
              query: query,
              style: AppTextStyles.button.copyWith(color: AppColors.textPrimary),
            ),
            subtitle: HighlightedText(text: person.role, query: query, style: AppTextStyles.body),
            tags: [_departmentTag(person.department)],
            trailing: HighlightedText(text: person.email, query: query, style: AppTextStyles.body),
          ),
        for (final position in positions)
          _Row(
            selected: false,
            onTap: () => onOpenPosition(position),
            leading: const DecoratedBox(
              decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
              child: SizedBox.square(dimension: 36, child: Icon(Icons.add, color: AppColors.primary)),
            ),
            title: Text(position.role, style: AppTextStyles.button.copyWith(color: AppColors.textPrimary)),
            subtitle: null,
            tags: [_departmentTag(position.department), CategoryTag(label: openPositionLabel)],
            trailing: null,
          ),
      ],
    );
  }

  static Widget _departmentTag(Department d) =>
      CategoryTag(label: d.label, background: d.background, foreground: d.foreground);
}

/// Linha clicável da lista, com borda azul quando selecionada.
class _Row extends StatelessWidget {
  const _Row({
    required this.selected,
    required this.onTap,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.tags,
    required this.trailing,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final List<Widget> tags;
  final Widget? trailing;

  /// A partir desta largura os dados ficam em colunas.
  static const _wideMin = 640.0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    final names = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, ?subtitle]);
    final tagWrap = Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: tags);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? const BorderSide(color: AppColors.primary, width: 2)
              : const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= _wideMin) {
                  return Row(
                    children: [
                      leading,
                      const SizedBox(width: AppSpacing.md),
                      Expanded(flex: 3, child: names),
                      Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: tagWrap)),
                      Expanded(flex: 3, child: trailing ?? const SizedBox.shrink()),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    leading,
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xs,
                        children: [names, tagWrap, ?trailing],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
