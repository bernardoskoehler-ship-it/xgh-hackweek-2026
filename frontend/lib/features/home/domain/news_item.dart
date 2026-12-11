/// Notícia resumida: título e data relativa.
class NewsItem {
  const NewsItem({required this.title, required this.date});

  factory NewsItem.fromJson(Map<String, dynamic> json) =>
      NewsItem(title: json['title'] as String, date: json['date'] as String);

  final String title;
  final String date;

  Map<String, dynamic> toJson() => {'title': title, 'date': date};
}
