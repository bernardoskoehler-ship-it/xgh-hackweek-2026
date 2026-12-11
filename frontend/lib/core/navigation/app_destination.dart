import 'package:flutter/material.dart';

/// Itens do menu lateral (rótulo, ícone e rota), nesta ordem. O menu é
/// montado a partir desta lista: para um item novo, basta incluí-lo aqui.
enum AppDestination {
  home('Início', Icons.home_outlined, '/inicio'),
  culture('Cultura e onboarding', Icons.article_outlined, '/cultura'),
  news('Mural corporativo', Icons.newspaper_outlined, '/noticias'),
  surveys('Pesquisas e feedback', Icons.chat_bubble_outline, '/pesquisas'),
  hierarchy('Hierarquia', Icons.account_tree_outlined, '/hierarquia'),
  tracks('Trilhas', Icons.trending_up, '/trilhas'),
  career('PDI', Icons.person_outline, '/pdi');

  const AppDestination(this.label, this.icon, this.route);

  final String label;
  final IconData icon;
  final String route;
}
