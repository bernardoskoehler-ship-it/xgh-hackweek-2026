import 'news_category.dart';

/// Notícia escrita pelo RH, antes de ser publicada.
class NewsDraft {
  const NewsDraft({required this.title, required this.message, required this.category});

  factory NewsDraft.fromJson(Map<String, dynamic> json) => NewsDraft(
        title: json['title'] as String,
        message: json['message'] as String,
        category: NewsCategory.fromJson(json['category'] as String),
      );

  final String title;
  final String message;
  final NewsCategory category;

  Map<String, dynamic> toJson() => {'title': title, 'message': message, 'category': category.toJson()};
}
