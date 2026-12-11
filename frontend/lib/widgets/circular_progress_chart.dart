import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Gráfico circular de progresso (anel) com a porcentagem no centro,
/// desenhado com CustomPaint.
class CircularProgressChart extends StatelessWidget {
  const CircularProgressChart({super.key, required this.value, this.size = 88, this.strokeWidth = 10});

  /// Progresso de 0.0 a 1.0.
  final double value;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final percent = '${(clamped * 100).round()}%';
    return Semantics(
      value: percent,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(value: clamped, strokeWidth: strokeWidth),
          child: Center(
            child: ExcludeSemantics(
              child: Text(percent, style: AppTextStyles.subtitle.copyWith(color: AppColors.textPrimary)),
            ),
          ),
        ),
      ),
    );
  }
}

// Anel de fundo azul-claro e arco azul a partir do topo, no sentido horário
class _RingPainter extends CustomPainter {
  const _RingPainter({required this.value, required this.strokeWidth});

  final double value;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ring = rect.deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(ring, 0, math.pi * 2, false, paint..color = AppColors.primaryLight);
    if (value > 0) {
      canvas.drawArc(ring, -math.pi / 2, math.pi * 2 * value, false, paint..color = AppColors.primary);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.strokeWidth != strokeWidth;
}
