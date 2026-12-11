import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import 'network_illustration.dart';

/// Cabeçalho de boas-vindas: saudação, cargo/time e ilustração.
class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key, required this.userName, required this.role, required this.team});

  final String userName;
  final String role;
  final String team;

  /// Abaixo desta largura a ilustração é escondida.
  static const _illustrationMinWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Olá, $userName!', style: AppTextStyles.title),
                  const SizedBox(height: AppSpacing.sm),
                  Text('$role · $team · seu resumo de hoje', style: AppTextStyles.body),
                ],
              ),
            ),
            if (constraints.maxWidth >= _illustrationMinWidth) ...[
              const SizedBox(width: AppSpacing.md),
              const NetworkIllustration(),
            ],
          ],
        ),
      ),
    );
  }
}
