import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../core/validation/validator.dart';
import '../../../../widgets/value_chip.dart';
import '../../domain/news_category.dart';
import '../../domain/news_draft.dart';

/// Formulário de publicação (abre dentro do NexusBottomSheet).
/// Fecha devolvendo true quando [onPublish] dá certo; senão mostra o erro.
class PublishNewsSheet extends StatefulWidget {
  const PublishNewsSheet({
    super.key,
    required this.categories,
    required this.titleValidator,
    required this.messageValidator,
    required this.onPublish,
  });

  final List<NewsCategory> categories;
  final Validator titleValidator;
  final Validator messageValidator;

  /// Publica e devolve null se deu certo, ou a mensagem de erro.
  final Future<String?> Function(NewsDraft draft) onPublish;

  @override
  State<PublishNewsSheet> createState() => _PublishNewsSheetState();
}

class _PublishNewsSheetState extends State<PublishNewsSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  late NewsCategory _category = widget.categories.first;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.onPublish(
      NewsDraft(title: _titleController.text, message: _messageController.text, category: _category),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Enter no título envia o formulário
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter): _submit,
              const SingleActivator(LogicalKeyboardKey.numpadEnter): _submit,
            },
            child: NexusTextFormField(
              label: 'Título',
              controller: _titleController,
              textInputAction: TextInputAction.next,
              validator: widget.titleValidator.validate,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          NexusTextFormField(
            label: 'Mensagem',
            controller: _messageController,
            maxLines: 3,
            validator: widget.messageValidator.validate,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Categoria', style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final category in widget.categories)
                ValueChip(
                  label: category.label,
                  selected: category == _category,
                  onTap: () => setState(() => _category = category),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(_error!, style: AppTextStyles.body.copyWith(color: AppColors.error)),
          ],
          const SizedBox(height: AppSpacing.lg),
          NexusButton(label: 'Publicar', isLoading: _sending, onPressed: _submit),
        ],
      ),
    );
  }
}
