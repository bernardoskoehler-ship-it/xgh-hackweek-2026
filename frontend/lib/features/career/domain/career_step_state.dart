import 'package:flutter/painting.dart';

import '../../../design_system/app_colors.dart';

/// Estado de uma etapa do caminho de carreira: rótulo, cores da etiqueta e
/// do marcador (tokens do design system). Para um estado novo, basta
/// incluí-lo aqui.
enum CareerStepState {
  done('concluido', 'Concluído', AppColors.successLight, AppColors.success, AppColors.success),
  current('atual', 'Você está aqui', AppColors.primary, AppColors.surface, AppColors.primary, ring: true),
  next('proximo', 'Próximo passo', AppColors.primaryLight, AppColors.primaryDark, AppColors.primaryLight),
  future('futuro', 'Futuro', AppColors.background, AppColors.textSecondary, AppColors.primaryLight);

  const CareerStepState(this.id, this.label, this.background, this.foreground, this.markerColor, {this.ring = false});

  /// Valor usado no JSON da API.
  final String id;
  final String label;

  /// Cores da etiqueta.
  final Color background;
  final Color foreground;

  /// Cor do marcador na linha do tempo; [ring] = anel em volta.
  final Color markerColor;
  final bool ring;

  static CareerStepState fromJson(String id) => values.firstWhere(
        (s) => s.id == id,
        orElse: () => throw FormatException('Estado de etapa desconhecido: $id'),
      );

  String toJson() => id;
}
