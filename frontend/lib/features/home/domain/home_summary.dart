import 'agenda_item.dart';
import 'birthday_item.dart';
import 'contact_item.dart';
import 'news_item.dart';
import 'pending_item.dart';
import 'progress_info.dart';

export 'agenda_item.dart';
export 'birthday_item.dart';
export 'contact_item.dart';
export 'news_item.dart';
export 'pending_item.dart';
export 'progress_info.dart';

/// Tudo o que a Home exibe.
class HomeSummary {
  const HomeSummary({
    required this.userName,
    required this.role,
    required this.team,
    required this.moods,
    required this.onboarding,
    required this.track,
    required this.news,
    required this.contacts,
    required this.agenda,
    required this.pending,
    required this.birthdays,
  });

  factory HomeSummary.fromJson(Map<String, dynamic> json) {
    // Converte uma lista JSON com o fromJson do item
    List<T> list<T>(String key, T Function(Map<String, dynamic>) fromJson) => [
          for (final item in json[key] as List) fromJson(item as Map<String, dynamic>),
        ];

    return HomeSummary(
      userName: json['userName'] as String,
      role: json['role'] as String,
      team: json['team'] as String,
      moods: [for (final mood in json['moods'] as List) mood as String],
      onboarding: ProgressInfo.fromJson(json['onboarding'] as Map<String, dynamic>),
      track: ProgressInfo.fromJson(json['track'] as Map<String, dynamic>),
      news: list('news', NewsItem.fromJson),
      contacts: list('contacts', ContactItem.fromJson),
      agenda: list('agenda', AgendaItem.fromJson),
      pending: list('pending', PendingItem.fromJson),
      birthdays: list('birthdays', BirthdayItem.fromJson),
    );
  }

  final String userName;
  final String role;
  final String team;
  final List<String> moods;
  final ProgressInfo onboarding;
  final ProgressInfo track;
  final List<NewsItem> news;
  final List<ContactItem> contacts;
  final List<AgendaItem> agenda;
  final List<PendingItem> pending;
  final List<BirthdayItem> birthdays;

  Map<String, dynamic> toJson() => {
        'userName': userName,
        'role': role,
        'team': team,
        'moods': moods,
        'onboarding': onboarding.toJson(),
        'track': track.toJson(),
        'news': [for (final i in news) i.toJson()],
        'contacts': [for (final i in contacts) i.toJson()],
        'agenda': [for (final i in agenda) i.toJson()],
        'pending': [for (final i in pending) i.toJson()],
        'birthdays': [for (final i in birthdays) i.toJson()],
      };

  /// Dados falsos só para dar forma ao esqueleto durante o carregamento.
  static const placeholder = HomeSummary(
    userName: 'Usuário',
    role: 'Cargo',
    team: 'Time',
    moods: ['Opção', 'Opção', 'Opção', 'Opção'],
    onboarding: ProgressInfo(label: 'Carregando', value: 0.5, nextStep: 'Carregando próximo passo'),
    track: ProgressInfo(label: 'Carregando', value: 0.5, nextStep: 'Carregando próximo passo'),
    news: [
      NewsItem(title: 'Carregando notícia', date: 'Data'),
      NewsItem(title: 'Carregando notícia', date: 'Data'),
      NewsItem(title: 'Carregando notícia', date: 'Data'),
    ],
    contacts: [
      ContactItem(name: 'Nome', role: 'Papel'),
      ContactItem(name: 'Nome', role: 'Papel'),
      ContactItem(name: 'Nome', role: 'Papel'),
    ],
    agenda: [
      AgendaItem(title: 'Compromisso', when: 'Dia'),
      AgendaItem(title: 'Compromisso', when: 'Dia'),
      AgendaItem(title: 'Compromisso', when: 'Dia'),
    ],
    pending: [
      PendingItem(title: 'Pendência', detail: 'Prazo'),
      PendingItem(title: 'Pendência', detail: 'Prazo'),
      PendingItem(title: 'Pendência', detail: 'Prazo'),
    ],
    birthdays: [
      BirthdayItem(name: 'Nome', occasion: 'Ocasião'),
      BirthdayItem(name: 'Nome', occasion: 'Ocasião'),
      BirthdayItem(name: 'Nome', occasion: 'Ocasião'),
    ],
  );
}
