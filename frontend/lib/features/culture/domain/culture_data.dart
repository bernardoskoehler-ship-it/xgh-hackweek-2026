import 'contact_item.dart';
import 'culture_section.dart';
import 'milestone_item.dart';
import 'onboarding_guide.dart';
import 'onboarding_progress.dart';
import 'onboarding_step.dart';
import 'policy_item.dart';
import 'resource_item.dart';
import 'statement_item.dart';

export 'contact_item.dart';
export 'culture_section.dart';
export 'milestone_item.dart';
export 'onboarding_guide.dart';
export 'onboarding_progress.dart';
export 'onboarding_step.dart';
export 'policy_item.dart';
export 'resource_item.dart';
export 'statement_item.dart';

/// Tudo o que a página Cultura e onboarding exibe.
class CultureData {
  const CultureData({
    required this.title,
    required this.subtitle,
    required this.documentMessage,
    required this.values,
    required this.missionVision,
    required this.policies,
    required this.guide,
    required this.resources,
    required this.firstDays,
    required this.contacts,
    required this.progress,
  });

  factory CultureData.fromJson(Map<String, dynamic> json) {
    // Atalho para ler um bloco {title, items}
    CultureSection<T> section<T>(String key, T Function(Map<String, dynamic>) fromJson) =>
        CultureSection.fromJson(json[key] as Map<String, dynamic>, (item) => fromJson(item as Map<String, dynamic>));

    return CultureData(
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      documentMessage: json['documentMessage'] as String,
      values: CultureSection.fromJson(json['values'] as Map<String, dynamic>, (item) => item as String),
      missionVision: section('missionVision', StatementItem.fromJson),
      policies: section('policies', PolicyItem.fromJson),
      guide: OnboardingGuide.fromJson(json['onboardingGuide'] as Map<String, dynamic>),
      resources: section('resources', ResourceItem.fromJson),
      firstDays: section('firstDays', MilestoneItem.fromJson),
      contacts: section('contacts', ContactItem.fromJson),
      progress: OnboardingProgress.fromJson(json['progress'] as Map<String, dynamic>),
    );
  }

  final String title;
  final String subtitle;

  /// Aviso ao abrir uma política ou material.
  final String documentMessage;

  final CultureSection<String> values;
  final CultureSection<StatementItem> missionVision;
  final CultureSection<PolicyItem> policies;
  final OnboardingGuide guide;
  final CultureSection<ResourceItem> resources;
  final CultureSection<MilestoneItem> firstDays;
  final CultureSection<ContactItem> contacts;
  final OnboardingProgress progress;

  /// Dados falsos só para dar forma ao esqueleto durante o carregamento.
  static const placeholder = CultureData(
    title: 'Carregando página',
    subtitle: 'Carregando descrição da página',
    documentMessage: '',
    values: CultureSection(title: 'Carregando', items: ['Valor', 'Valor', 'Valor', 'Valor']),
    missionVision: CultureSection(title: 'Carregando', items: [
      StatementItem(label: 'Rótulo', text: 'Frase curta'),
      StatementItem(label: 'Rótulo', text: 'Frase curta'),
      StatementItem(label: 'Rótulo', text: 'Frase curta'),
    ]),
    policies: CultureSection(title: 'Carregando', items: [
      PolicyItem(id: '1', title: 'Documento', format: 'PDF'),
      PolicyItem(id: '2', title: 'Documento', format: 'PDF'),
      PolicyItem(id: '3', title: 'Documento', format: 'PDF'),
    ]),
    guide: OnboardingGuide(title: 'Carregando', doneLabel: 'Status', pendingLabel: 'Status', steps: [
      OnboardingStep(id: '1', title: 'Passo', done: false),
      OnboardingStep(id: '2', title: 'Passo', done: false),
      OnboardingStep(id: '3', title: 'Passo', done: false),
    ]),
    resources: CultureSection(title: 'Carregando', items: [
      ResourceItem(id: '1', title: 'Material', actionLabel: 'Ação'),
      ResourceItem(id: '2', title: 'Material', actionLabel: 'Ação'),
      ResourceItem(id: '3', title: 'Material', actionLabel: 'Ação'),
    ]),
    firstDays: CultureSection(title: 'Carregando', items: [
      MilestoneItem(label: 'Dia', description: 'Marco'),
      MilestoneItem(label: 'Dia', description: 'Marco'),
      MilestoneItem(label: 'Dia', description: 'Marco'),
    ]),
    contacts: CultureSection(title: 'Carregando', items: [
      ContactItem(subject: 'Assunto', owner: 'Área'),
      ContactItem(subject: 'Assunto', owner: 'Área'),
      ContactItem(subject: 'Assunto', owner: 'Área'),
    ]),
    progress: OnboardingProgress(
      title: 'Carregando',
      label: 'Carregando',
      value: 0.5,
      nextStep: 'Carregando próximo passo',
      actionLabel: 'Ação',
      actionMessage: '',
    ),
  );
}
