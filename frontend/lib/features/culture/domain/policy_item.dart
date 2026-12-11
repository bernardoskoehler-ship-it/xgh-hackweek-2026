/// Política da empresa disponível como documento.
class PolicyItem {
  const PolicyItem({required this.id, required this.title, required this.format});

  factory PolicyItem.fromJson(Map<String, dynamic> json) => PolicyItem(
        id: json['id'] as String,
        title: json['title'] as String,
        format: json['format'] as String,
      );

  final String id;
  final String title;

  /// Formato mostrado à direita, ex.: "PDF".
  final String format;
}
