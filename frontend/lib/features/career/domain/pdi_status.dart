import 'package:flutter/painting.dart';

import '../../../design_system/app_colors.dart';

/// Status de uma meta do PDI, com rótulo e cores da etiqueta (tokens do
/// design system). Para um status novo, basta incluí-lo aqui: etiquetas e
/// seletor usam esta lista.
enum PdiStatus {
  notStarted('nao-iniciada', 'Não iniciada', AppColors.background, AppColors.textSecondary),
  inProgress('em-andamento', 'Em andamento', AppColors.accentLight, AppColors.accentDark),
  done('concluida', 'Concluída', AppColors.successLight, AppColors.success);

  const PdiStatus(this.id, this.label, this.background, this.foreground);

  /// Valor usado no JSON da API.
  final String id;
  final String label;
  final Color background;
  final Color foreground;

  static PdiStatus fromJson(String id) => values.firstWhere(
        (s) => s.id == id,
        orElse: () => throw FormatException('Status de PDI desconhecido: $id'),
      );

  String toJson() => id;
}
