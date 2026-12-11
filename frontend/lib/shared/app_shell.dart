import 'package:flutter/material.dart';

import '../core/layout/screen_size.dart';
import '../core/navigation/app_destination.dart';
import '../core/navigation/app_routes.dart';
import '../design_system/nexus_design_system.dart';
import 'app_sidebar.dart';
import 'sidebar_controller.dart';

/// Casca das páginas internas: menu lateral + conteúdo com scroll.
/// 1000 px ou mais: menu fixo (aberto ou recolhido, conforme o
/// [sidebarController]). Abaixo disso: menu em Drawer, sempre aberto.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.current,
    required this.onLogout,
    required this.sidebarController,
    required this.builder,
    this.destinations = AppDestination.values,
  });

  static const sidebarWidth = 230.0;
  static const collapsedSidebarWidth = 72.0;

  /// Largura máxima do conteúdo em telas muito largas.
  static const contentMaxWidth = 1400.0;

  /// Destino da página aberta (fica destacado no menu).
  final AppDestination current;

  /// Limpa a sessão; a casca cuida de voltar ao login.
  final VoidCallback onLogout;

  /// Estado do menu, compartilhado entre as páginas.
  final SidebarController sidebarController;

  /// Monta o conteúdo; recebe a faixa de tela para ajustar colunas.
  final Widget Function(BuildContext context, ScreenSize size) builder;

  final List<AppDestination> destinations;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Mantém o estado da página ao trocar entre menu fixo e Drawer
  final _pageKey = GlobalKey();

  // Abre a rota do item escolhido (entra no histórico do navegador)
  void _onSelected(BuildContext context, AppDestination destination) {
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold?.isDrawerOpen ?? false) scaffold!.closeDrawer();
    if (destination == widget.current) return;
    Navigator.pushNamed(context, destination.route);
  }

  // Encerra a sessão mockada e volta ao login limpando o histórico
  void _logout(BuildContext context) {
    widget.onLogout();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = ScreenSize.fromWidth(constraints.maxWidth);

        // Builder garante um context abaixo do Scaffold (Drawer e SnackBar)
        // [toggle] nulo no Drawer: lá o menu fica sempre aberto
        Widget sidebar({VoidCallback? toggle}) => FocusTraversalGroup(
              child: Builder(
                builder: (ctx) => AppSidebar(
                  destinations: widget.destinations,
                  selected: widget.current,
                  collapsed: widget.sidebarController.isCollapsed,
                  onToggle: toggle,
                  onSelected: (d) => _onSelected(ctx, d),
                  onLogout: () => _logout(ctx),
                ),
              ),
            );

        // Conteúdo centralizado, selecionável e com scroll pela roda do mouse
        final content = FocusTraversalGroup(
          child: SelectionArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppShell.contentMaxWidth),
                  child: KeyedSubtree(key: _pageKey, child: widget.builder(context, size)),
                ),
              ),
            ),
          ),
        );

        if (size == ScreenSize.desktop) {
          return Scaffold(
            body: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Abre e recolhe com animação de 200 ms
                ListenableBuilder(
                  listenable: widget.sidebarController,
                  builder: (context, _) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    width: widget.sidebarController.isCollapsed
                        ? AppShell.collapsedSidebarWidth
                        : AppShell.sidebarWidth,
                    child: sidebar(toggle: widget.sidebarController.toggle),
                  ),
                ),
                Expanded(child: content),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: NexusAppBar(
            title: widget.current.label,
            leading: Builder(
              builder: (ctx) => IconButton(
                tooltip: 'Abrir menu',
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
          ),
          drawer: Drawer(
            width: AppShell.sidebarWidth,
            backgroundColor: AppColors.primary,
            shape: const RoundedRectangleBorder(),
            child: sidebar(),
          ),
          body: content,
        );
      },
    );
  }
}
