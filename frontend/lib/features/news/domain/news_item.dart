import 'news_category.dart';
import 'news_thumbnail.dart';

/// Notícia do mural.
class NewsItem {
  const NewsItem({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.when,
    required this.thumbnail,
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) => NewsItem(
        id: json['id'] as String,
        category: NewsCategory.fromJson(json['category'] as String),
        title: json['title'] as String,
        summary: json['summary'] as String,
        when: json['when'] as String,
        thumbnail: NewsThumbnail.fromJson(json['thumbnail'] as String?),
      );

  final String id;
  final NewsCategory category;
  final String title;
  final String summary;

  /// Quando foi publicada, ex.: "Ontem".
  final String when;
  final NewsThumbnail thumbnail;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.toJson(),
        'title': title,
        'summary': summary,
        'when': when,
        'thumbnail': thumbnail.toJson(),
      };
}
