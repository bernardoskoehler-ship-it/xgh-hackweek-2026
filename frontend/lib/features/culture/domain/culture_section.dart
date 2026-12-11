/// Bloco da página com título e itens (ex.: "Políticas" e seus documentos).
class CultureSection<T> {
  const CultureSection({required this.title, required this.items});

  /// Converte o JSON {title, items} usando o fromJson do item.
  factory CultureSection.fromJson(Map<String, dynamic> json, T Function(Object? item) itemFromJson) =>
      CultureSection(
        title: json['title'] as String,
        items: [for (final item in json['items'] as List) itemFromJson(item)],
      );

  final String title;
  final List<T> items;
}
