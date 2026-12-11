import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../../../widgets/label_value_row.dart';
import '../../../../widgets/person_avatar.dart';
import '../../domain/career_profile.dart';

/// Cartão do perfil: avatar, nome com a situação, cargo, e-mail, dados
/// (gestor, desde, nível) e "Editar perfil". Estreito: tudo empilhado.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.managerLabel,
    required this.sinceLabel,
    required this.levelLabel,
    required this.editLabel,
    required this.onEdit,
  });

  final CareerProfile profile;
  final String managerLabel;
  final String sinceLabel;
  final String levelLabel;
  final String editLabel;
  final VoidCallback onEdit;

  static const _wideMin = 820.0;
  static const _detailsWidth = 260.0;

  @override
  Widget build(BuildContext context) {
    final avatar = PersonAvatar(
      initials: profile.initials,
      photoUrl: profile.photoUrl,
      background: AppColors.primaryLight,
      foreground: AppColors.primaryDark,
      size: 88,
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm + AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(profile.name, style: AppTextStyles.profileName),
            CategoryTag(label: profile.status, background: AppColors.successLight, foreground: AppColors.success),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text('${profile.role} · ${profile.team}', style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
        Text(profile.email, style: AppTextStyles.body),
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (profile.manager != null) LabelValueRow(label: managerLabel, value: profile.manager!),
        LabelValueRow(label: sinceLabel, value: profile.since),
        LabelValueRow(label: levelLabel, value: profile.level),
      ],
    );
    final button = NexusButton(
      label: editLabel,
      type: NexusButtonType.secondary,
      fullWidth: false,
      radius: AppRadius.md,
      onPressed: onEdit,
    );

    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= _wideMin
            ? Row(
                spacing: AppSpacing.lg,
                children: [
                  avatar,
                  Expanded(child: texts),
                  SizedBox(width: _detailsWidth, child: details),
                  button,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [avatar, texts, details, button],
              ),
      ),
    );
  }
}
