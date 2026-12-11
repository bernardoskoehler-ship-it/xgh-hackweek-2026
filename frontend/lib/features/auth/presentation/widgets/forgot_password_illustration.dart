import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Ilustração da recuperação de senha: cadeado com envelope, desenhada com CustomPaint.
class ForgotPasswordIllustration extends StatelessWidget {
  const ForgotPasswordIllustration({super.key, this.width = 480});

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

/// Desenha em um canvas de referência 480x350 e escala para o tamanho real.
class _IllustrationPainter extends CustomPainter {
  const _IllustrationPainter();

  static const baseWidth = 480.0;
  static const baseHeight = 350.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Escala tudo a partir do canvas de referência
    canvas.scale(size.width / baseWidth);

    final fill = Paint()..style = PaintingStyle.fill;

    // Sombra elíptica embaixo
    fill.color = AppColors.primaryLight;
    canvas.drawOval(Rect.fromCenter(center: const Offset(240, 325), width: 476, height: 34), fill);

    // Alça do cadeado: arco navy com traço grosso
    final shackle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..color = AppColors.navy;
    final shacklePath = Path()
      ..moveTo(102, 140)
      ..lineTo(102, 86)
      ..arcToPoint(const Offset(240, 86), radius: const Radius.circular(69))
      ..lineTo(240, 140);
    canvas.drawPath(shacklePath, shackle);

    // Corpo do cadeado
    fill.color = AppColors.primary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(71, 130, 200, 175), const Radius.circular(AppRadius.lg)),
      fill,
    );

    // Buraco da fechadura: círculo com haste para baixo
    fill.color = AppColors.surface;
    canvas.drawCircle(const Offset(171, 201), 22, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(164, 201, 14, 61), const Radius.circular(7)),
      fill,
    );

    // Envelope: fundo branco
    final envelope = RRect.fromRectAndRadius(
      const Rect.fromLTWH(253, 180, 180, 125),
      const Radius.circular(AppRadius.md),
    );
    canvas.drawRRect(envelope, fill);

    // Aba em "V" amarela
    final flap = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.miter
      ..color = AppColors.accent;
    final flapPath = Path()
      ..moveTo(262, 188)
      ..lineTo(343, 253)
      ..lineTo(424, 188);
    canvas.drawPath(flapPath, flap);

    // Borda grossa do envelope (por cima da aba)
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = AppColors.navy;
    canvas.drawRRect(envelope, frame);

    // Bolinhas decorativas
    _circle(canvas, const Offset(40, 73), 15, AppColors.accent);
    _circle(canvas, const Offset(452, 48), 22, AppColors.primaryLight);
    _circle(canvas, const Offset(458, 248), 12, AppColors.primary);
  }

  // Desenha um círculo preenchido
  void _circle(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(center, radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _IllustrationPainter oldDelegate) => false;
}
