/// Material de apoio (manual, FAQ...) e o texto da ação, ex.: "Abrir".
class ResourceItem {
  const ResourceItem({required this.id, required this.title, required this.actionLabel});

  factory ResourceItem.fromJson(Map<String, dynamic> json) => ResourceItem(
        id: json['id'] as String,
        title: json['title'] as String,
        actionLabel: json['actionLabel'] as String,
      );

  final String id;
  final String title;
  final String actionLabel;
}
