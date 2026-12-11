import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Duas pessoas estilizadas (cabeça e ombros): a da frente com cabeça
/// amarela e corpo azul; a de trás em azul-claro.
class MentoringIllustration extends StatelessWidget {
  const MentoringIllustration({super.key, this.width = 170});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: AspectRatio(
          aspectRatio: _PeoplePainter.baseWidth / _PeoplePainter.baseHeight,
          child: const CustomPaint(painter: _PeoplePainter()),
        ),
      ),
    );
  }
}

/// Desenha em um canvas de referência 170x140 e escala para o tamanho real.
class _PeoplePainter extends CustomPainter {
  const _PeoplePainter();

  static const baseWidth = 170.0;
  static const baseHeight = 140.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / baseWidth);
    final fill = Paint()..style = PaintingStyle.fill;

    // Pessoa de trás (desenhada primeiro)
    _person(canvas, fill, head: const Offset(128, 50), headRadius: 24, body: const Rect.fromLTRB(92, 86, 164, 140), color: AppColors.primaryLight);
    // Pessoa da frente
    canvas.drawCircle(const Offset(52, 32), 30, fill..color = AppColors.accent);
    _body(canvas, fill, const Rect.fromLTRB(4, 72, 92, 140), AppColors.primary);
  }

  void _person(Canvas canvas, Paint fill,
      {required Offset head, required double headRadius, required Rect body, required Color color}) {
    canvas.drawCircle(head, headRadius, fill..color = color);
    _body(canvas, fill, body, color);
  }

  // Ombros: retângulo com o topo arredondado
  void _body(Canvas canvas, Paint fill, Rect rect, Color color) {
    final top = Radius.circular(rect.width / 2);
    canvas.drawRRect(RRect.fromRectAndCorners(rect, topLeft: top, topRight: top), fill..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
