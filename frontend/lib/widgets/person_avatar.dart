import 'package:flutter/material.dart';

import '../design_system/nexus_design_system.dart';

/// Avatar circular: foto se houver [photoUrl]; senão (ou se a imagem
/// falhar) as iniciais sobre a cor do time.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
    required this.initials,
    required this.background,
    required this.foreground,
    this.photoUrl,
    this.size = 36,
  });

  final String initials;
  final Color background;
  final Color foreground;
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = _Initials(initials: initials, background: background, foreground: foreground, size: size);
    final url = photoUrl;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? fallback
            : ClipOval(
                child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
              ),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.initials, required this.background, required this.foreground, required this.size});

  final String initials;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Avatar grande usa o estilo de subtítulo; o pequeno, o de rótulo
    final style = size >= 56 ? AppTextStyles.subtitle : AppTextStyles.label;
    return DecoratedBox(
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Center(child: Text(initials, style: style.copyWith(color: foreground))),
    );
  }
}
