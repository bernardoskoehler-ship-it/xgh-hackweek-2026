import 'package:flutter/material.dart';

import '../core/text/remove_accents.dart';
import '../design_system/nexus_design_system.dart';

/// Texto com o trecho buscado destacado (sem diferenciar maiúsculas e acentos).
class HighlightedText extends StatelessWidget {
  const HighlightedText({super.key, required this.text, required this.query, required this.style});

  final String text;
  final String query;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final needle = removeAccents(query.trim());
    final index = needle.isEmpty ? -1 : removeAccents(text).indexOf(needle);
    if (index < 0) return Text(text, style: style);

    final end = index + needle.length;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, end),
            style: const TextStyle(backgroundColor: AppColors.accentLight, fontWeight: FontWeight.w700),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
    );
  }
}
