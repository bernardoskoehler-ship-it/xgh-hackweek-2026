import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../domain/certificate.dart';
import 'card_title.dart';

/// Cartão "Certificados": ícone, título e data.
class CertificatesCard extends StatelessWidget {
  const CertificatesCard({super.key, required this.title, required this.certificates});

  final String title;
  final List<Certificate> certificates;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg - AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          CardTitle(title: title),
          for (final c in certificates)
            Row(
              spacing: AppSpacing.sm + AppSpacing.xs,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(Icons.workspace_premium_outlined, color: AppColors.accentDark),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.title, style: AppTextStyles.label),
                      Text(c.date, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
