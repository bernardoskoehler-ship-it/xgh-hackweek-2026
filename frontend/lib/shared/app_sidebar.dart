import 'package:flutter/material.dart';

import '../core/navigation/app_destination.dart';
import '../design_system/nexus_design_system.dart';

/// Menu lateral: marca, itens (ícone + nome) montados a partir da lista de
/// destinos e "Sair". Com pouca largura mostra só os ícones (com Tooltip).
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.onLogout,
    this.collapsed = false,
    this.onToggle,
  });

  final List<AppDestination> destinations;
  final AppDestination selected;
  final ValueChanged<AppDestination> onSelected;
  final VoidCallback onLogout;

  /// Estado escolhido (define o ícone e o texto do botão de alternar).
  final bool collapsed;

  /// Alterna aberto/recolhido; nulo = sem botão (ex.: no Drawer).
  final VoidCallback? onToggle;

  /// Abaixo desta largura os nomes somem (inclusive durante a animação).
  static const _labelsMinWidth = 160.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primary,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showLabels = constraints.maxWidth >= _labelsMinWidth;
            final padding = showLabels ? AppSpacing.md : AppSpacing.sm + AppSpacing.xs;
            return Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(showLabels),
                  const SizedBox(height: AppSpacing.md),
                  // Itens com scroll, para caber em telas baixas
                  Expanded(
                    child: ListView(
                      children: [
                        for (final destination in destinations)
                          _SidebarItem(
                            label: destination.label,
                            icon: destination.icon,
                            showLabel: showLabels,
                            selected: destination == selected,
                            onTap: () => onSelected(destination),
                          ),
                      ],
                    ),
                  ),
                  _SidebarItem(
                    label: 'Sair',
                    icon: Icons.logout,
                    showLabel: showLabels,
                    selected: false,
                    onTap: onLogout,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Aberto: logo + botão na mesma linha. Recolhido: "N" em círculo + botão embaixo
  Widget _header(bool showLabels) {
    final toggle = onToggle == null ? null : _ToggleButton(collapsed: collapsed, onPressed: onToggle!);
    if (showLabels) {
      return Row(
        children: [
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: AppSpacing.md - AppSpacing.xs),
              child: Text('Nexus', style: AppTextStyles.logo, overflow: TextOverflow.clip, softWrap: false),
            ),
          ),
          ?toggle,
        ],
      );
    }
    return Column(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.surface,
          child: Text('N', style: AppTextStyles.subtitle.copyWith(color: AppColors.primary)),
        ),
        if (toggle != null) ...[const SizedBox(height: AppSpacing.sm), toggle],
      ],
    );
  }
}

/// Botão que recolhe ou abre o menu.
class _ToggleButton extends StatelessWidget {
  const _ToggleButton({required this.collapsed, required this.onPressed});

  final bool collapsed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = collapsed ? 'Abrir menu' : 'Recolher menu';
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: IconButton(
        tooltip: label,
        color: AppColors.surface,
        icon: Icon(collapsed ? Icons.menu : Icons.arrow_back),
        onPressed: onPressed,
      ),
    );
  }
}

/// Item do menu: ícone e nome. Selecionado: fundo branco, texto e ícone
/// azul escuro em negrito. Sem nome, mostra o Tooltip.
class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.showLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool showLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.md);
    final color = selected ? AppColors.primaryDark : AppColors.surface;
    final style = selected
        ? AppTextStyles.body.copyWith(color: color, fontWeight: FontWeight.w700)
        : AppTextStyles.body.copyWith(color: color);

    Widget item = Material(
      color: selected ? AppColors.surface : Colors.transparent,
      borderRadius: radius,
      // Hover e foco visíveis sobre o fundo azul; cursor de clique no site
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        mouseCursor: SystemMouseCursors.click,
        hoverColor: selected ? AppColors.primaryLight : AppColors.surface.withValues(alpha: 0.12),
        focusColor: selected ? AppColors.primaryLight : AppColors.surface.withValues(alpha: 0.24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: showLabel ? AppSpacing.md - AppSpacing.xs : 0,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              mainAxisAlignment: showLabel ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: color),
                if (showLabel) ...[
                  const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                  Expanded(child: Text(label, style: style, overflow: TextOverflow.ellipsis)),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (!showLabel) item = Tooltip(message: label, child: item);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Semantics(selected: selected, button: true, label: showLabel ? null : label, child: item),
    );
  }
}
