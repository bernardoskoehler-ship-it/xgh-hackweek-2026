import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/filter_pill.dart';
import '../../domain/pdi_goal.dart';
import '../../domain/pdi_status.dart';

/// Conteúdo do bottom sheet de uma meta: meta, prazo, seletor de status e
/// "Salvar". [onSave] devolve null se deu certo, ou a mensagem de erro.
class PdiGoalSheet extends StatefulWidget {
  const PdiGoalSheet({
    super.key,
    required this.goal,
    required this.deadline,
    required this.statusLabel,
    required this.saveLabel,
    required this.onSave,
    this.statuses = PdiStatus.values,
  });

  final PdiGoal goal;

  /// Prazo já formatado (ex.: "Prazo: mar/2026").
  final String deadline;
  final String statusLabel;
  final String saveLabel;
  final Future<String?> Function(PdiStatus status) onSave;
  final List<PdiStatus> statuses;

  @override
  State<PdiGoalSheet> createState() => _PdiGoalSheetState();
}

class _PdiGoalSheetState extends State<PdiGoalSheet> {
  late PdiStatus _selected = widget.goal.status;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(_selected);
    if (!mounted) return;
    // Deu certo: fecha o sheet; senão mostra o erro aqui mesmo
    if (error == null) return Navigator.pop(context, true);
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.goal.title, style: AppTextStyles.subtitle),
        const SizedBox(height: AppSpacing.xs),
        Text(widget.deadline, style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.lg),
        Text(widget.statusLabel, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final status in widget.statuses)
              FilterPill(
                label: status.label,
                selected: status == _selected,
                onTap: () => setState(() => _selected = status),
              ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(_error!, style: AppTextStyles.body.copyWith(color: AppColors.error)),
        ],
        const SizedBox(height: AppSpacing.lg),
        NexusButton(label: widget.saveLabel, radius: AppRadius.md, isLoading: _saving, onPressed: _save),
      ],
    );
  }
}
