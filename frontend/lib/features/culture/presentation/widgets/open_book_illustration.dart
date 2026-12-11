import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';

/// Livro aberto: página azul, página navy, linhas brancas e bolinha amarela.
class OpenBookIllustration extends StatelessWidget {
  const OpenBookIllustration({super.key, this.width = 170});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        child: AspectRatio(
          aspectRatio: _OpenBookPainter.baseWidth / _OpenBookPainter.baseHeight,
          child: const CustomPaint(painter: _OpenBookPainter()),
        ),
      ),
    );
  }
}

/// Desenha em um canvas de referência 170x125 e escala para o tamanho real.
class _OpenBookPainter extends CustomPainter {
  const _OpenBookPainter();

  static const baseWidth = 170.0;
  static const baseHeight = 125.0;

  static const _pageWidth = 81.0;
  static const _pageHeight = 100.0;
  static const _pageTop = 22.0;
  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / baseWidth);
    final fill = Paint()..style = PaintingStyle.fill;
    const radius = Radius.circular(AppRadius.sm);

    // Páginas: esquerda azul e direita navy
    const left = Rect.fromLTWH(baseWidth / 2 - _gap / 2 - _pageWidth, _pageTop, _pageWidth, _pageHeight);
    const right = Rect.fromLTWH(baseWidth / 2 + _gap / 2, _pageTop, _pageWidth, _pageHeight);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(left, radius), fill..color = AppColors.primary)
      ..drawRRect(RRect.fromRectAndRadius(right, radius), fill..color = AppColors.navy);

    // Duas linhas brancas em cada página
    final line = Paint()
      ..color = AppColors.surface
      ..strokeWidth = 5;
    for (final page in [left, right]) {
      for (final y in [page.top + 27, page.top + 43]) {
        canvas.drawLine(Offset(page.left + 18, y), Offset(page.right - 18, y), line);
      }
    }

    // Bolinha amarela no topo, entre as páginas
    canvas.drawCircle(const Offset(baseWidth / 2, 20), 18, fill..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
