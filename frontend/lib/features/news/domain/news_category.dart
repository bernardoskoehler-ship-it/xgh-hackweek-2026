/// Categorias do mural. Os filtros e o seletor de publicação são montados
/// a partir desta lista: para uma categoria nova, basta incluí-la aqui.
enum NewsCategory {
  all('todas', 'Todas', publishable: false),
  announcements('comunicados', 'Comunicados', publishable: true),
  events('eventos', 'Eventos', publishable: true),
  recognitions('reconhecimentos', 'Reconhecimentos', publishable: false);

  const NewsCategory(this.id, this.label, {required this.publishable});

  /// Valor usado no JSON da API.
  final String id;
  final String label;

  /// O RH pode publicar nesta categoria?
  final bool publishable;

  /// Categorias que aparecem no formulário de publicação.
  static List<NewsCategory> get publishableValues => [for (final c in values) if (c.publishable) c];

  /// O filtro [this] mostra notícias da categoria [category]?
  bool includes(NewsCategory category) => this == all || this == category;

  static NewsCategory fromJson(String id) => values.firstWhere(
        (c) => c.id == id,
        orElse: () => throw FormatException('Categoria desconhecida: $id'),
      );

  String toJson() => id;
}
