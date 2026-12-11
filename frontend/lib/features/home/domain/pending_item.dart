/// Pendência do colaborador: título e detalhe (prazo, duração...).
class PendingItem {
  const PendingItem({required this.title, required this.detail});

  factory PendingItem.fromJson(Map<String, dynamic> json) =>
      PendingItem(title: json['title'] as String, detail: json['detail'] as String);

  final String title;
  final String detail;

  Map<String, dynamic> toJson() => {'title': title, 'detail': detail};
}
