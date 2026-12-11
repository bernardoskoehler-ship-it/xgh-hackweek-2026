import 'package:flutter/painting.dart';

import '../../../design_system/app_colors.dart';

/// Tipo da trilha, com as cores da faixa do cartão e da etiqueta (tokens do
/// design system). Para um tipo novo, basta incluí-lo aqui.
enum TrackKind {
  mandatory('obrigatoria', 'Obrigatória', AppColors.primaryLight, AppColors.primaryDark),
  recommended('recomendada', 'Recomendada', AppColors.successLight, AppColors.success),
  career('carreira', 'Carreira', AppColors.accentLight, AppColors.accentDark);

  const TrackKind(this.id, this.label, this.background, this.foreground);

  /// Valor usado no JSON da API.
  final String id;
  final String label;
  final Color background;
  final Color foreground;

  static TrackKind fromJson(String id) => values.firstWhere(
        (k) => k.id == id,
        orElse: () => throw FormatException('Tipo de trilha desconhecido: $id'),
      );

  String toJson() => id;
}
