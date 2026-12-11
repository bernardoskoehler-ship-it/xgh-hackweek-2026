import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../design_system/nexus_design_system.dart';
import '../domain/auth_repository.dart';
import 'forgot_password_controller.dart';
import 'widgets/auth_layout.dart';
import 'widgets/forgot_password_illustration.dart';

/// Página de recuperação de senha: pede o e-mail e envia o link pela API.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.repository});

  final AuthRepository repository;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final _controller = ForgotPasswordController(repository: widget.repository);

  @override
  void dispose() {
    _emailController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_controller.isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ok = await _controller.sendResetLink(_emailController.text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_controller.errorMessage!)));
      return;
    }

    await NexusDialog.info(
      context,
      title: 'Link enviado',
      message: 'Enviamos as instruções para o e-mail informado. Confira sua caixa de entrada.',
    );
    // Ao fechar o diálogo, volta para o login
    if (mounted) AppRoutes.backOr(context, AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    // Mesmo layout de duas colunas do login
    return AuthLayout(
      illustration: const ForgotPasswordIllustration(),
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
          const Text('Recuperar senha', style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Informe seu e-mail e enviaremos um link para criar uma nova senha.',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSpacing.lg),
          // Enter no campo de e-mail envia o formulário
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter): _submit,
              const SingleActivator(LogicalKeyboardKey.numpadEnter): _submit,
            },
            child: NexusTextFormField(
              label: 'E-mail',
              hint: 'Digite seu e-mail corporativo',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: _controller.emailValidator.validate,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => NexusButton(
              label: 'Enviar link',
              isLoading: _controller.isLoading,
              onPressed: _submit,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => AppRoutes.backOr(context, AppRoutes.login),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
            ),
            child: Text(
              'Voltar para o login',
              style: AppTextStyles.body.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
