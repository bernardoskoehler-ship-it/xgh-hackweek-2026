import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Três círculos ligados em triângulo (azul, amarelo e navy), desenhados com código.
class NetworkIllustration extends StatelessWidget {
  const NetworkIllustration({super.key, this.width = 170});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: AspectRatio(
          aspectRatio: _NetworkPainter.baseWidth / _NetworkPainter.baseHeight,
          child: const CustomPaint(painter: _NetworkPainter()),
        ),
      ),
    );
  }
}

/// Desenha em um canvas de referência 170x125 e escala para o tamanho real.
class _NetworkPainter extends CustomPainter {
  const _NetworkPainter();

  static const baseWidth = 170.0;
  static const baseHeight = 125.0;

  static const _top = Offset(85, 32);
  static const _left = Offset(29, 94);
  static const _right = Offset(141, 94);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / baseWidth);

    // Linhas que ligam os círculos
    final line = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(_top, _left, line)
      ..drawLine(_top, _right, line)
      ..drawLine(_left, _right, line);

    // Círculos por cima das linhas
    final fill = Paint()..style = PaintingStyle.fill;
    canvas
      ..drawCircle(_top, 30, fill..color = AppColors.primary)
      ..drawCircle(_left, 25, fill..color = AppColors.accent)
      ..drawCircle(_right, 25, fill..color = AppColors.navy);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
