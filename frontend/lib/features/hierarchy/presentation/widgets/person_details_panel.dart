import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../domain/org_person.dart';
import '../../../../widgets/person_avatar.dart';

/// Detalhes da pessoa: SÓ foto, nome, cargo e e-mail (com botão de copiar).
/// Sem pessoa, mostra o convite para selecionar. [framed] = dentro de card.
class PersonDetailsPanel extends StatelessWidget {
  const PersonDetailsPanel({
    super.key,
    required this.person,
    required this.emptyLabel,
    required this.copyLabel,
    required this.closeLabel,
    required this.onCopyEmail,
    required this.onClose,
    this.framed = true,
  });

  final OrgPerson? person;
  final String emptyLabel;
  final String copyLabel;
  final String closeLabel;
  final ValueChanged<String> onCopyEmail;
  final VoidCallback onClose;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final current = person;
    final content = current == null
        ? NexusEmptyState(icon: Icons.person_search_outlined, title: emptyLabel)
        : _details(current);
    return framed ? NexusCard(padding: const EdgeInsets.all(AppSpacing.lg), child: content) : content;
  }

  Widget _details(OrgPerson person) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(tooltip: closeLabel, icon: const Icon(Icons.close), onPressed: onClose),
        ),
        Center(
          child: PersonAvatar(
            initials: person.initials,
            photoUrl: person.photoUrl,
            background: person.department.background,
            foreground: person.department.foreground,
            size: 72,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(person.name, style: AppTextStyles.subtitle, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xs),
        Text(person.role, style: AppTextStyles.body, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            const Icon(Icons.mail_outline, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(person.email, style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
            ),
            IconButton(
              tooltip: copyLabel,
              icon: const Icon(Icons.copy_outlined, size: 20),
              color: AppColors.primary,
              onPressed: () => onCopyEmail(person.email),
            ),
          ],
        ),
      ],
    );
  }
}
