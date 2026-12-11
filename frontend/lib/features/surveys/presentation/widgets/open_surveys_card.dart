import 'package:flutter/material.dart';

import '../../../../widgets/list_card.dart';
import '../../domain/open_survey.dart';

/// Card "Pesquisas abertas": cada linha abre a pesquisa.
class OpenSurveysCard extends StatelessWidget {
  const OpenSurveysCard({super.key, required this.title, required this.surveys, required this.onOpen});

  final String title;
  final List<OpenSurvey> surveys;
  final ValueChanged<OpenSurvey> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListCard(
      title: title,
      entries: [for (final s in surveys) (label: s.title, value: s.status)],
      onEntryTap: (index) => onOpen(surveys[index]),
    );
  }
}
