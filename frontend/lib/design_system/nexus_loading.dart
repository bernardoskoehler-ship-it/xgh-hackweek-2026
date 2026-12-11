import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'app_colors.dart';

/// Envolve qualquer tela/lista e mostra o esqueleto enquanto [isLoading] for true.
/// Use dados falsos (placeholders) no [child] para o esqueleto ter forma.
class NexusSkeleton extends StatelessWidget {
  const NexusSkeleton({super.key, required this.isLoading, required this.child});

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(enabled: isLoading, child: child);
  }
}

/// Indicador de carregamento simples, centralizado.
class NexusLoadingIndicator extends StatelessWidget {
  const NexusLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
  }
}
