import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Carinha sorridente amarela com olhos e sorriso navy.
class SmileyIllustration extends StatelessWidget {
  const SmileyIllustration({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(dimension: size, child: const CustomPaint(painter: _SmileyPainter())),
    );
  }
}

/// Desenha em um canvas de referência 100x100 e escala para o tamanho real.
class _SmileyPainter extends CustomPainter {
  const _SmileyPainter();

  static const _base = 100.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _base);
    canvas.drawCircle(const Offset(50, 50), 50, Paint()..color = AppColors.accent);

    // Olhos
    final navy = Paint()..color = AppColors.navy;
    canvas
      ..drawCircle(const Offset(35, 40), 6, navy)
      ..drawCircle(const Offset(65, 40), 6, navy);

    // Sorriso: arco na metade de baixo
    final smile = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(const Rect.fromLTWH(30, 38, 40, 34), 0.35, 2.44, false, smile);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
