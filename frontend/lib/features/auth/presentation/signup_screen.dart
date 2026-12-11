import 'package:flutter/material.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../design_system/nexus_design_system.dart';

/// Placeholder da página de cadastro.
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Voltar: página anterior ou, se abriu direto pela URL, o login
      appBar: NexusAppBar(
        title: 'Cadastro',
        showBack: true,
        onBack: () => AppRoutes.backOr(context, AppRoutes.login),
      ),
      body: const Center(
        child: Text('Tela de cadastro em construção.', style: AppTextStyles.body),
      ),
    );
  }
}
