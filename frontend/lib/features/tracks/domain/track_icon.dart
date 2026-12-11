import 'package:flutter/material.dart';

/// Ícone da faixa do cartão (o JSON manda só o nome). Para um ícone novo,
/// basta incluí-lo aqui.
enum TrackIcon {
  book('book', Icons.menu_book_outlined),
  heart('heart', Icons.favorite_border),
  chat('chat', Icons.chat_bubble_outline),
  people('people', Icons.groups_outlined),
  shield('shield', Icons.shield_outlined),
  chart('chart', Icons.insights_outlined);

  const TrackIcon(this.id, this.icon);

  final String id;
  final IconData icon;

  /// Nome desconhecido vira o livro, para a tela não quebrar.
  static TrackIcon fromJson(String? id) => values.firstWhere((i) => i.id == id, orElse: () => book);

  String toJson() => id;
}
