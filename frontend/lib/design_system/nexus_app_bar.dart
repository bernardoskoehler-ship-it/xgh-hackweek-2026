import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_styles.dart';

class NexusAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NexusAppBar({super.key, required this.title, this.showBack = false, this.actions, this.leading, this.onBack});

  final String title;
  final bool showBack;
  final List<Widget>? actions;

  /// Widget à esquerda (ex.: ícone de menu). Ignorado se [showBack] for true.
  final Widget? leading;

  /// Ação do botão voltar; padrão: fecha a página atual.
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              tooltip: 'Voltar',
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack ?? () => Navigator.maybePop(context),
            )
          : leading,
      title: Text(title, style: AppTextStyles.subtitle.copyWith(color: Colors.white)),
      actions: actions,
    );
  }
}
