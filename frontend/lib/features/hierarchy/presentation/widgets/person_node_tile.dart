import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/highlighted_text.dart';
import '../../domain/org_person.dart';
import '../../../../widgets/person_avatar.dart';

/// Cartão de uma pessoa na árvore: avatar, nome, cargo e, se tiver
/// liderados, o botão de abrir/fechar com o número de liderados diretos.
class PersonNodeTile extends StatelessWidget {
  const PersonNodeTile({
    super.key,
    required this.person,
    required this.directReports,
    required this.canToggle,
    required this.expanded,
    required this.selected,
    required this.query,
    required this.showReportsLabel,
    required this.hideReportsLabel,
    required this.onSelect,
    required this.onToggle,
  });

  final OrgPerson person;
  final int directReports;

  /// Tem liderados visíveis para abrir/fechar?
  final bool canToggle;
  final bool expanded;
  final bool selected;

  /// Trecho buscado, para destacar no nome e no cargo.
  final String query;
  final String showReportsLabel;
  final String hideReportsLabel;
  final VoidCallback onSelect;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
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
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm + AppSpacing.xs, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
            child: Row(
              children: [
                PersonAvatar(
                  initials: person.initials,
                  photoUrl: person.photoUrl,
                  background: person.department.background,
                  foreground: person.department.foreground,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HighlightedText(
                        text: person.name,
                        query: query,
                        style: AppTextStyles.button.copyWith(color: AppColors.textPrimary),
                      ),
                      HighlightedText(text: person.role, query: query, style: AppTextStyles.body),
                    ],
                  ),
                ),
                if (canToggle) _toggle() else const SizedBox(width: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Seta + número de liderados; o toque aqui não seleciona a pessoa
  Widget _toggle() {
    final label = expanded ? hideReportsLabel : showReportsLabel;
    return Semantics(
      button: true,
      expanded: expanded,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$directReports', style: AppTextStyles.label.copyWith(color: AppColors.primaryDark)),
                Icon(expanded ? Icons.expand_less : Icons.expand_more, size: 20, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
