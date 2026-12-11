import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Ilustração da tela de login: monitor com organograma, desenhada com CustomPaint.
class LoginIllustration extends StatelessWidget {
  const LoginIllustration({super.key, this.width = 480});

  /// Largura máxima da ilustração (a altura segue a proporção).
  final double width;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: AspectRatio(
        aspectRatio: _IllustrationPainter.baseWidth / _IllustrationPainter.baseHeight,
        child: const CustomPaint(painter: _IllustrationPainter()),
      ),
    );
  }
}

/// Desenha em um canvas de referência 480x330 e escala para o tamanho real.
class _IllustrationPainter extends CustomPainter {
  const _IllustrationPainter();

  static const baseWidth = 480.0;
  static const baseHeight = 330.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Escala tudo a partir do canvas de referência
    canvas.scale(size.width / baseWidth);

    final fill = Paint()..style = PaintingStyle.fill;

    // Sombra elíptica embaixo do monitor
    fill.color = AppColors.primaryLight;
    canvas.drawOval(Rect.fromCenter(center: const Offset(240, 305), width: 476, height: 34), fill);

    // Base do monitor (trapézio)
    fill.color = AppColors.navy;
    final stand = Path()
      ..moveTo(212, 240)
      ..lineTo(268, 240)
      ..lineTo(278, 298)
      ..lineTo(202, 298)
      ..close();
    canvas.drawPath(stand, fill);

    // Tela branca com moldura navy de borda 6
    final screen = RRect.fromRectAndRadius(
      const Rect.fromLTWH(61, 13, 358, 231),
      const Radius.circular(AppRadius.md),
    );
    fill.color = AppColors.surface;
    canvas.drawRRect(screen, fill);
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppColors.navy;
    canvas.drawRRect(screen, frame);

    // Linhas do organograma
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = AppColors.primary;
    canvas.drawLine(const Offset(240, 72), const Offset(240, 185), line);
    canvas.drawLine(const Offset(152, 128), const Offset(328, 128), line);
    canvas.drawLine(const Offset(152, 128), const Offset(152, 185), line);
    canvas.drawLine(const Offset(328, 128), const Offset(328, 185), line);

    // Nós do organograma: 1 no topo e 3 embaixo
    _circle(canvas, const Offset(240, 72), 27, AppColors.primary);
    _circle(canvas, const Offset(152, 185), 25, AppColors.primary);
    _circle(canvas, const Offset(240, 185), 25, AppColors.accent);
    _circle(canvas, const Offset(328, 185), 25, AppColors.primary);

    // Bolinhas decorativas ao redor do monitor
    _circle(canvas, const Offset(40, 53), 15, AppColors.accent);
    _circle(canvas, const Offset(452, 28), 22, AppColors.primaryLight);
    _circle(canvas, const Offset(458, 228), 12, AppColors.primary);
  }

  // Desenha um círculo preenchido
  void _circle(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter oldDelegate) => false;
}
