import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Aparência do marcador de uma etapa: cor, preenchido ou só contorno, e
/// anel externo (ex.: "você está aqui").
typedef TimelineMarker = ({Color color, bool filled, bool ring});

/// Etapa da linha do tempo: título, subtítulo, marcador e etiqueta opcional.
class TimelineEntry {
  const TimelineEntry({required this.title, required this.subtitle, required this.marker, this.badge});

  final String title;
  final String subtitle;
  final TimelineMarker marker;
  final Widget? badge;
}

/// Linha do tempo desenhada com código: horizontal (marcadores ligados por
/// linhas e textos embaixo) ou [vertical] (marcadores à esquerda).
class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.entries, this.vertical = false, this.onTap});

  final List<TimelineEntry> entries;
  final bool vertical;
  final ValueChanged<int>? onTap;

  static const _marker = 20.0;
  static const _line = 2.0;

  // Linha que liga uma etapa à seguinte: verde se a anterior foi concluída
  Color _lineColor(int index) =>
      entries[index].marker.filled && !entries[index].marker.ring ? entries[index].marker.color : AppColors.primaryLight;

  Widget _texts(TimelineEntry entry, CrossAxisAlignment align) {
    final textAlign = align == CrossAxisAlignment.center ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(entry.title, style: AppTextStyles.label, textAlign: textAlign),
        Text(entry.subtitle, style: AppTextStyles.body, textAlign: textAlign),
        if (entry.badge != null) ...[const SizedBox(height: AppSpacing.xs), entry.badge!],
      ],
    );
  }

  Widget _tappable(int index, Widget child) {
    if (onTap == null) return child;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => onTap!(index),
        child: Padding(padding: const EdgeInsets.all(AppSpacing.xs), child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => vertical ? _buildVertical() : _buildHorizontal();

  Widget _buildHorizontal() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < entries.length; i++)
          Expanded(
            child: _tappable(
              i,
              Column(
                children: [
                  // Meia linha de cada lado do marcador
                  Row(
                    children: [
                      Expanded(child: i == 0 ? const SizedBox.shrink() : _hLine(_lineColor(i - 1))),
                      // Altura fixa (com espaço do anel) para as linhas alinharem
                      SizedBox(
                        height: _marker + AppSpacing.sm,
                        child: Center(child: _Dot(marker: entries[i].marker, size: _marker)),
                      ),
                      Expanded(child: i == entries.length - 1 ? const SizedBox.shrink() : _hLine(_lineColor(i))),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _texts(entries[i], CrossAxisAlignment.center),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildVertical() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < entries.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Marcador e a linha descendo até a próxima etapa
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: _Dot(marker: entries[i].marker, size: _marker),
                    ),
                    if (i < entries.length - 1)
                      Expanded(child: Container(width: _line, color: _lineColor(i))),
                  ],
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < entries.length - 1 ? AppSpacing.md : 0),
                    child: _tappable(i, _texts(entries[i], CrossAxisAlignment.start)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _hLine(Color color) => Container(height: _line, color: color);
}

/// Marcador redondo (com anel opcional).
class _Dot extends StatelessWidget {
  const _Dot({required this.marker, required this.size});

  final TimelineMarker marker;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: marker.filled ? marker.color : AppColors.surface,
        border: Border.all(color: marker.color, width: 2),
      ),
    );
    if (!marker.ring) return dot;
    // Anel claro em volta do marcador
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryLight),
      child: dot,
    );
  }
}
