import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../../../widgets/category_tag.dart';
import '../../../../widgets/score_chip.dart';

/// Card "Pesquisa de clima": pergunta, notas de 1 a [scale], legenda e botão.
/// Depois de respondida mostra a etiqueta e desabilita tudo.
class ClimateSurveyCard extends StatelessWidget {
  const ClimateSurveyCard({
    super.key,
    required this.title,
    required this.question,
    required this.legend,
    required this.scale,
    required this.answerLabel,
    required this.answeredLabel,
    required this.selectedScore,
    required this.answered,
    required this.canAnswer,
    required this.isLoading,
    required this.onSelectScore,
    required this.onAnswer,
  });

  final String title;
  final String question;
  final String legend;
  final int scale;
  final String answerLabel;
  final String answeredLabel;
  final int? selectedScore;
  final bool answered;
  final bool canAnswer;
  final bool isLoading;
  final ValueChanged<int> onSelectScore;
  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(title, style: AppTextStyles.subtitle),
              if (answered) CategoryTag(label: answeredLabel),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(question, style: AppTextStyles.body.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (var score = 1; score <= scale; score++)
                ScoreChip(
                  score: score,
                  selected: score == selectedScore,
                  onTap: answered ? null : () => onSelectScore(score),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(legend, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.md),
          NexusButton(
            label: answerLabel,
            fullWidth: false,
            isLoading: isLoading,
            onPressed: canAnswer ? onAnswer : null,
          ),
        ],
      ),
    );
  }
}
