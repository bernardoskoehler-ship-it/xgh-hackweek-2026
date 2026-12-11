import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../design_system/nexus_design_system.dart';
import '../../domain/news_thumbnail.dart';

/// Miniatura 120x92 de uma notícia: fundo claro com um desenho simples.
class NewsThumbnailArt extends StatelessWidget {
  const NewsThumbnailArt({super.key, required this.thumbnail});

  final NewsThumbnail thumbnail;

  static const width = 120.0;
  static const height = 92.0;

  // Fundo e cor do desenho de cada miniatura
  (Color, Color) get _colors => switch (thumbnail) {
        NewsThumbnail.house => (AppColors.primaryLight, AppColors.primary),
        NewsThumbnail.circle => (AppColors.accentLight, AppColors.accent),
        NewsThumbnail.star => (AppColors.successLight, AppColors.success),
      };

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _colors;
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.tile)),
        child: CustomPaint(painter: _ThumbnailPainter(thumbnail, foreground)),
      ),
    );
  }
}

class _ThumbnailPainter extends CustomPainter {
  const _ThumbnailPainter(this.thumbnail, this.color);

  final NewsThumbnail thumbnail;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final fill = Paint()..color = color;
    switch (thumbnail) {
      case NewsThumbnail.house:
        // Telhado em triângulo sobre a base
        final path = Path()
          ..moveTo(center.dx, center.dy - 28)
          ..lineTo(center.dx + 38, center.dy - 2)
          ..lineTo(center.dx + 38, center.dy + 34)
          ..lineTo(center.dx - 38, center.dy + 34)
          ..lineTo(center.dx - 38, center.dy - 2)
          ..close();
        canvas.drawPath(path, fill);
      case NewsThumbnail.circle:
        canvas.drawCircle(center, 27, fill);
      case NewsThumbnail.star:
        canvas.drawPath(_star(center, 36, 15), fill);
    }
  }

  // Estrela de 5 pontas
  static Path _star(Offset center, double outer, double inner) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -pi / 2 + i * pi / 5;
      final point = center + Offset(cos(angle) * radius, sin(angle) * radius);
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _ThumbnailPainter old) => old.thumbnail != thumbnail || old.color != color;
}
