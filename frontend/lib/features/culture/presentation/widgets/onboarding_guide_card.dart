import 'package:flutter/material.dart';

import '../../domain/culture_data.dart';
import '../../../../widgets/list_card.dart';

/// Card "Guia de onboarding": tocar num passo alterna entre feito e pendente.
class OnboardingGuideCard extends StatelessWidget {
  const OnboardingGuideCard({
    super.key,
    required this.title,
    required this.doneLabel,
    required this.pendingLabel,
    required this.steps,
    required this.onToggle,
  });

  final String title;
  final String doneLabel;
  final String pendingLabel;
  final List<OnboardingStep> steps;
  final ValueChanged<OnboardingStep> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: title,
      entries: [
        // Numeração na ordem dos passos: "1. Conheça a empresa"
        for (var i = 0; i < steps.length; i++)
          (label: '${i + 1}. ${steps[i].title}', value: steps[i].done ? doneLabel : pendingLabel),
      ],
      onEntryTap: (index) => onToggle(steps[index]),
    );
  }
}
