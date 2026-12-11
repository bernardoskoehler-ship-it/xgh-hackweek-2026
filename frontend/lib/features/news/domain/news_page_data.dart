import 'birthday_item.dart';
import 'event_item.dart';
import 'news_category.dart';
import 'news_item.dart';
import 'news_labels.dart';
import 'news_thumbnail.dart';

export 'birthday_item.dart';
export 'event_item.dart';
export 'news_category.dart';
export 'news_item.dart';
export 'news_labels.dart';
export 'news_thumbnail.dart';

/// Tudo o que a página Mural corporativo exibe.
class NewsPageData {
  const NewsPageData({
    required this.title,
    required this.labels,
    required this.featured,
    required this.news,
    required this.eventsTitle,
    required this.events,
    required this.birthdaysTitle,
    required this.birthdays,
  });

  /// Junta as respostas de GET /news, /events e /birthdays.
  factory NewsPageData.fromJson(Map<String, dynamic> json) {
    final page = json['news'] as Map<String, dynamic>;
    final events = json['events'] as Map<String, dynamic>;
    final birthdays = json['birthdays'] as Map<String, dynamic>;
    List<Map<String, dynamic>> items(Map<String, dynamic> section) =>
        [for (final item in section['items'] as List) item as Map<String, dynamic>];

    return NewsPageData(
      title: page['title'] as String,
      labels: NewsLabels.fromJson(page['labels'] as Map<String, dynamic>),
      featured: NewsItem.fromJson(page['featured'] as Map<String, dynamic>),
      news: [for (final item in items(page)) NewsItem.fromJson(item)],
      eventsTitle: events['title'] as String,
      events: [for (final item in items(events)) EventItem.fromJson(item)],
      birthdaysTitle: birthdays['title'] as String,
      birthdays: [for (final item in items(birthdays)) BirthdayItem.fromJson(item)],
    );
  }

  final String title;
  final NewsLabels labels;
  final NewsItem featured;
  final List<NewsItem> news;
  final String eventsTitle;
  final List<EventItem> events;
  final String birthdaysTitle;
  final List<BirthdayItem> birthdays;

  /// Mesmos dados com uma notícia nova no topo do feed.
  NewsPageData withNewsOnTop(NewsItem item) => NewsPageData(
        title: title,
        labels: labels,
        featured: featured,
        news: [item, ...news],
        eventsTitle: eventsTitle,
        events: events,
        birthdaysTitle: birthdaysTitle,
        birthdays: birthdays,
      );

  Map<String, dynamic> toJson() => {
        'news': {
          'title': title,
          'labels': labels.toJson(),
          'featured': featured.toJson(),
          'items': [for (final n in news) n.toJson()],
        },
        'events': {
          'title': eventsTitle,
          'items': [for (final e in events) e.toJson()],
        },
        'birthdays': {
          'title': birthdaysTitle,
          'items': [for (final b in birthdays) b.toJson()],
        },
      };

  /// Dados falsos só para dar forma ao esqueleto durante o carregamento.
  static const placeholder = NewsPageData(
    title: 'Carregando página',
    labels: NewsLabels(
      featured: 'Destaque',
      read: 'Carregando',
      publish: 'Carregando ação',
      opening: '',
      published: '',
      empty: '',
    ),
    featured: NewsItem(
      id: 'p0',
      category: NewsCategory.announcements,
      title: 'Carregando notícia em destaque',
      summary: 'Carregando resumo da notícia em destaque.',
      when: '',
      thumbnail: NewsThumbnail.house,
    ),
    news: [
      NewsItem(id: 'p1', category: NewsCategory.announcements, title: 'Carregando notícia', summary: 'Resumo', when: 'Data', thumbnail: NewsThumbnail.house),
      NewsItem(id: 'p2', category: NewsCategory.announcements, title: 'Carregando notícia', summary: 'Resumo', when: 'Data', thumbnail: NewsThumbnail.circle),
      NewsItem(id: 'p3', category: NewsCategory.recognitions, title: 'Carregando notícia', summary: 'Resumo', when: 'Data', thumbnail: NewsThumbnail.star),
    ],
    eventsTitle: 'Carregando',
    events: [
      EventItem(id: 'p1', date: '00/00', title: 'Evento', location: 'Local'),
      EventItem(id: 'p2', date: '00/00', title: 'Evento', location: 'Local'),
      EventItem(id: 'p3', date: '00/00', title: 'Evento', location: 'Local'),
    ],
    birthdaysTitle: 'Carregando',
    birthdays: [
      BirthdayItem(name: 'Nome', detail: 'Detalhe'),
      BirthdayItem(name: 'Nome', detail: 'Detalhe'),
    ],
  );
}
