import 'package:flutter/foundation.dart';

/// Estado do menu lateral (aberto ou recolhido). Criado uma vez no main.dart
/// e injetado no AppShell, para a escolha valer em todas as páginas.
abstract class SidebarController extends ChangeNotifier {
  bool get isCollapsed;
  void toggle();
}

/// Implementação simples, em memória.
class DefaultSidebarController extends SidebarController {
  DefaultSidebarController({this._collapsed = false});

  bool _collapsed;

  @override
  bool get isCollapsed => _collapsed;

  @override
  void toggle() {
    _collapsed = !_collapsed;
    notifyListeners();
  }
}
