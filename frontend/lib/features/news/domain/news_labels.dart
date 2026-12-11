/// Textos da página que vêm da API (botões, avisos e estado vazio).
class NewsLabels {
  const NewsLabels({
    required this.featured,
    required this.read,
    required this.publish,
    required this.opening,
    required this.published,
    required this.empty,
  });

  factory NewsLabels.fromJson(Map<String, dynamic> json) => NewsLabels(
        featured: json['featured'] as String,
        read: json['read'] as String,
        publish: json['publish'] as String,
        opening: json['opening'] as String,
        published: json['published'] as String,
        empty: json['empty'] as String,
      );

  /// Etiqueta do destaque, ex.: "Destaque".
  final String featured;

  /// Botão do destaque, ex.: "Ler notícia".
  final String read;

  /// Botão de publicar do RH.
  final String publish;

  /// Aviso ao abrir uma notícia.
  final String opening;

  /// Aviso após publicar.
  final String published;

  /// Filtro sem notícias.
  final String empty;

  Map<String, dynamic> toJson() => {
        'featured': featured,
        'read': read,
        'publish': publish,
        'opening': opening,
        'published': published,
        'empty': empty,
      };
}
