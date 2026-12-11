import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';
import 'person_avatar.dart';

/// Cartão de pessoa compacto: avatar, nome e cargo. [highlighted] = borda
/// de 2 px azul e fundo claro (ex.: "você" no organograma).
class CompactPersonCard extends StatelessWidget {
  const CompactPersonCard({
    super.key,
    required this.name,
    required this.role,
    required this.initials,
    required this.avatarBackground,
    required this.avatarForeground,
    this.photoUrl,
    this.highlighted = false,
    this.onTap,
  });

  final String name;
  final String role;
  final String initials;
  final Color avatarBackground;
  final Color avatarForeground;
  final String? photoUrl;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    return Semantics(
      button: onTap != null,
      selected: highlighted,
      child: Material(
        color: highlighted ? AppColors.background : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: highlighted
              ? const BorderSide(color: AppColors.primary, width: 2)
              : const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                PersonAvatar(
                  initials: initials,
                  photoUrl: photoUrl,
                  background: avatarBackground,
                  foreground: avatarForeground,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTextStyles.label, overflow: TextOverflow.ellipsis),
                      Text(role, style: AppTextStyles.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
