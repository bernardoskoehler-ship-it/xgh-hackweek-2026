import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../design_system/nexus_design_system.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';
import 'login_controller.dart';
import 'widgets/auth_layout.dart';
import 'widgets/login_illustration.dart';

/// Página de login: só desenha o formulário; as regras ficam no [LoginController].
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.repository, required this.session});

  final AuthRepository repository;
  final AuthSession session;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final _controller = LoginController(repository: widget.repository, session: widget.session);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  // Mostra os erros nos campos e, se estiver tudo certo, entra no site
  Future<void> _submit() async {
    if (_controller.isBusy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ok = await _controller.login(email: _emailController.text, password: _passwordController.text);
    if (!mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_controller.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Layout de duas colunas compartilhado com as outras páginas de autenticação
    return AuthLayout(
      illustration: const LoginIllustration(),
      form: _buildForm(),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Entrar', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          const Text('Boas-vindas de volta!', style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.lg),
          NexusTextFormField(
            label: 'E-mail',
            hint: 'Digite seu e-mail',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: _controller.emailValidator.validate,
          ),
          const SizedBox(height: AppSpacing.md),
          // Enter no campo de senha envia o formulário
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter): _submit,
              const SingleActivator(LogicalKeyboardKey.numpadEnter): _submit,
            },
            child: NexusTextFormField(
              label: 'Senha',
              hint: 'Digite sua senha',
              controller: _passwordController,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: _controller.passwordValidator.validate,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => NexusButton(
              label: 'Entrar',
              isLoading: _controller.isBusy,
              onPressed: _submit,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildLink('Esqueceu a senha?', AppRoutes.forgotPassword),
          _buildLink('Não tem conta? Cadastre-se', AppRoutes.signup),
        ],
      ),
    );
  }

  // Link de texto azul alinhado à esquerda que abre outra página
  Widget _buildLink(String label, String route) {
    return TextButton(
      onPressed: () => Navigator.pushNamed(context, route),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
      ),
      child: Text(label, style: AppTextStyles.body.copyWith(color: AppColors.primary)),
    );
  }
}
