import 'package:flutter/material.dart';

/// Rota de página do site: carrega o título que vai para a aba do navegador.
class NexusPageRoute<T> extends MaterialPageRoute<T> {
  NexusPageRoute({required super.builder, required super.settings, required this.pageTitle});

  /// Ex.: "Nexus | Início".
  final String pageTitle;
}
