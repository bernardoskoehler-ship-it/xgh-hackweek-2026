import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Página 404: endereço que não existe no site.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key, required this.onGoHome});

  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SelectionArea(
        child: NexusEmptyState(
          icon: Icons.search_off_outlined,
          title: 'Página não encontrada',
          message: 'O endereço que você abriu não existe no site.',
          actionLabel: 'Ir para o início',
          onAction: onGoHome,
        ),
      ),
    );
  }
}
