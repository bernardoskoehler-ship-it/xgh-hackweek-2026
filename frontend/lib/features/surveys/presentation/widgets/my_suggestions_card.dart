import 'package:flutter/material.dart';

import '../../../../widgets/list_card.dart';
import '../../domain/suggestion.dart';

/// Card "Minhas sugestões": assunto e status.
class MySuggestionsCard extends StatelessWidget {
  const MySuggestionsCard({super.key, required this.title, required this.suggestions});

  final String title;
  final List<Suggestion> suggestions;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: title,
      entries: [for (final s in suggestions) (label: s.subject, value: s.status)],
    );
  }
}
