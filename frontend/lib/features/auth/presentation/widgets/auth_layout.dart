import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Layout das telas de autenticação: ilustração à esquerda e formulário à direita.
/// Abaixo de 800 px mostra só o formulário, com o logo acima.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.illustration, required this.form});

  /// Ilustração da coluna esquerda (até 480 de largura).
  final Widget illustration;

  /// Formulário da coluna direita.
  final Widget form;

  // Medidas de layout das telas de autenticação
  static const _breakpoint = 800.0;
  static const _leftPadding = 40.0;
  static const _formPaddingH = 70.0;
  static const _formMaxWidth = 460.0;
  static const _illustrationWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Tela estreita: só o formulário
          if (constraints.maxWidth < _breakpoint) return _buildMobile();

          // Tela larga: duas colunas de mesma largura
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildLeftColumn()),
              Expanded(child: _buildRightColumn()),
            ],
          );
        },
      ),
    );
  }

  // Coluna esquerda: logo, ilustração e frase
  Widget _buildLeftColumn() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.all(_leftPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLogo(),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _illustrationWidth),
                child: illustration,
              ),
            ),
          ),
          const SizedBox(
            width: double.infinity,
            child: Text(
              'Pessoas, cultura e desenvolvimento conectados.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // Coluna direita: formulário centralizado
  Widget _buildRightColumn() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: _formPaddingH, vertical: AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _formMaxWidth),
          child: form,
        ),
      ),
    );
  }

  // Layout mobile: formulário em tela cheia, com logo acima e rolagem
  Widget _buildMobile() {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _formMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLogo(),
                const SizedBox(height: AppSpacing.xl),
                form,
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Logo "Nexus" em azul
  Widget _buildLogo() {
    return Text('Nexus', style: AppTextStyles.title.copyWith(color: AppColors.primary));
  }
}
