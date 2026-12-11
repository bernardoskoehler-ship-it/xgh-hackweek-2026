import 'package:flutter/painting.dart';

import '../../../design_system/app_colors.dart';

/// Times da empresa, com as cores da etiqueta e do avatar (tokens do design
/// system). Para um time novo, basta incluí-lo aqui: legenda, etiquetas e
/// contagens usam esta lista.
enum Department {
  board('diretoria', 'Diretoria', AppColors.primary, AppColors.surface, isTeam: false),
  product('produto', 'Produto', AppColors.primaryLight, AppColors.primaryDark),
  technology('tecnologia', 'Tecnologia', AppColors.successLight, AppColors.success),
  commercial('comercial', 'Comercial', AppColors.accentLight, AppColors.accentDark),
  peopleCulture('pessoas-cultura', 'Pessoas e Cultura', AppColors.roseLight, AppColors.rose);

  const Department(this.id, this.label, this.background, this.foreground, {this.isTeam = true});

  /// Valor usado no JSON da API.
  final String id;
  final String label;
  final Color background;
  final Color foreground;

  /// Entra na legenda e na contagem de times? (a Diretoria não entra)
  final bool isTeam;

  static List<Department> get teams => [for (final d in values) if (d.isTeam) d];

  static Department fromJson(String id) => values.firstWhere(
        (d) => d.id == id,
        orElse: () => throw FormatException('Time desconhecido: $id'),
      );

  String toJson() => id;
}
