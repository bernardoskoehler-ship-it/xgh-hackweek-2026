import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../core/validation/validator.dart';
import '../../../../widgets/labeled_checkbox.dart';

/// Card "Sugestões e feedback": assunto, mensagem, anônimo e enviar.
/// Limpa o formulário quando [onSend] devolve true.
class FeedbackFormCard extends StatefulWidget {
  const FeedbackFormCard({
    super.key,
    required this.title,
    required this.subjectLabel,
    required this.messageLabel,
    required this.anonymousLabel,
    required this.sendLabel,
    required this.subjectValidator,
    required this.messageValidator,
    required this.isSending,
    required this.onSend,
  });

  final String title;
  final String subjectLabel;
  final String messageLabel;
  final String anonymousLabel;
  final String sendLabel;
  final Validator subjectValidator;
  final Validator messageValidator;
  final bool isSending;

  /// Envia e devolve true se deu certo.
  final Future<bool> Function(String subject, String message, bool anonymous) onSend;

  @override
  State<FeedbackFormCard> createState() => _FeedbackFormCardState();
}

class _FeedbackFormCardState extends State<FeedbackFormCard> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _anonymous = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.isSending) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ok = await widget.onSend(_subjectController.text, _messageController.text, _anonymous);
    if (!ok || !mounted) return;
    // Enviado: limpa os campos e a marcação
    _formKey.currentState?.reset();
    _subjectController.clear();
    _messageController.clear();
    setState(() => _anonymous = false);
  }

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: AppTextStyles.subtitle),
            const SizedBox(height: AppSpacing.md),
            // Enter no assunto envia o formulário
            CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.enter): _submit,
                const SingleActivator(LogicalKeyboardKey.numpadEnter): _submit,
              },
              child: NexusTextFormField(
                label: widget.subjectLabel,
                controller: _subjectController,
                textInputAction: TextInputAction.next,
                validator: widget.subjectValidator.validate,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            NexusTextFormField(
              label: widget.messageLabel,
              controller: _messageController,
              maxLines: 3,
              validator: widget.messageValidator.validate,
            ),
            const SizedBox(height: AppSpacing.sm),
            LabeledCheckbox(
              label: widget.anonymousLabel,
              value: _anonymous,
              onChanged: (value) => setState(() => _anonymous = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: NexusButton(
                label: widget.sendLabel,
                fullWidth: false,
                isLoading: widget.isSending,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
