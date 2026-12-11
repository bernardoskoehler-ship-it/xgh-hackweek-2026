/// Faixas de largura da tela, usadas pela casca e pelas grades.
enum ScreenSize {
  mobile(1),
  tablet(2),
  desktop(3);

  const ScreenSize(this.columns);

  /// Quantidade de colunas da grade de conteúdo.
  final int columns;

  static const tabletMin = 700.0;
  static const desktopMin = 1000.0;

  /// Converte a largura disponível na faixa correspondente.
  static ScreenSize fromWidth(double width) {
    if (width >= desktopMin) return desktop;
    if (width >= tabletMin) return tablet;
    return mobile;
  }
}
