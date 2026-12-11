import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Resumo de um número (ex.: Colaboradores · 22 · em 4 times).
typedef StatItem = ({String label, int value, String detail});

/// Cartões de resumo lado a lado ou, com [stacked], um embaixo do outro.
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.items, this.stacked = false});

  final List<StatItem> items;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final cards = [for (final item in items) _StatCard(item: item)];
    if (stacked) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpacing.grid, children: cards);
    }
    return Row(spacing: AppSpacing.grid, children: [for (final card in cards) Expanded(child: card)]);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});

  final StatItem item;

  @override
  Widget build(BuildContext context) {
    return NexusCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.label, style: AppTextStyles.body),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${item.value}', style: AppTextStyles.title),
              const SizedBox(width: AppSpacing.sm),
              Flexible(child: Text(item.detail, style: AppTextStyles.body)),
            ],
          ),
        ],
      ),
    );
  }
}
