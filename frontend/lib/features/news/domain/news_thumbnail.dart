/// Desenho da miniatura de uma notícia.
enum NewsThumbnail {
  house,
  circle,
  star;

  /// Valor desconhecido vira a casa (padrão).
  static NewsThumbnail fromJson(String? name) =>
      values.firstWhere((t) => t.name == name, orElse: () => house);

  String toJson() => name;
}
