import 'package:flutter/material.dart';

import '../../../core/layout/screen_size.dart';
import '../../../core/state/view_status.dart';
import '../../../design_system/nexus_design_system.dart';
import '../domain/feedback_sender.dart';
import '../domain/mood_recorder.dart';
import '../domain/surveys_page_data.dart';
import '../domain/surveys_repository.dart';
import 'surveys_controller.dart';
import 'widgets/climate_survey_card.dart';
import 'widgets/feedback_form_card.dart';
import 'widgets/mood_banner.dart';
import 'widgets/my_suggestions_card.dart';
import 'widgets/open_surveys_card.dart';
import 'widgets/weekly_mood_card.dart';

/// Conteúdo da página Pesquisas e feedback. Recebe as abstrações pelo
/// construtor, o nome de quem está logado e a faixa de tela.
class SurveysScreen extends StatefulWidget {
  const SurveysScreen({
    super.key,
    required this.repository,
    required this.moodRecorder,
    required this.feedbackSender,
    required this.screenSize,
    this.authorName,
  });

  final SurveysRepository repository;
  final MoodRecorder moodRecorder;
  final FeedbackSender feedbackSender;
  final ScreenSize screenSize;
  final String? authorName;

  @override
  State<SurveysScreen> createState() => _SurveysScreenState();
}

class _SurveysScreenState extends State<SurveysScreen> {
  /// Largura fixa da coluna da direita no desktop.
  static const _sideWidth = 310.0;

  late final _controller = SurveysController(
    repository: widget.repository,
    moodRecorder: widget.moodRecorder,
    feedbackSender: widget.feedbackSender,
    authorName: widget.authorName,
  );

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onMood(MoodOption mood) async {
    final message = await _controller.recordMood(mood);
    if (mounted) _showSnack(message);
  }

  // Envia a nota; sucesso abre o diálogo de agradecimento
  Future<void> _onAnswer(SurveysLabels labels) async {
    final error = await _controller.answerClimate();
    if (!mounted) return;
    if (error != null) return _showSnack(error);
    await NexusDialog.info(context, title: labels.answerSentTitle, message: labels.answerSentMessage);
  }

  Future<bool> _onSend(SurveysLabels labels, String subject, String message, bool anonymous) async {
    final error = await _controller.sendFeedback(subject: subject, message: message, anonymous: anonymous);
    if (mounted) _showSnack(error ?? labels.feedbackSent);
    return error == null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => switch (_controller.status) {
        ViewStatus.error => NexusEmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Não foi possível carregar',
            message: _controller.errorMessage ?? 'Tente novamente.',
            actionLabel: 'Tentar de novo',
            onAction: _controller.load,
          ),
        ViewStatus.initial || ViewStatus.loading => NexusSkeleton(
            isLoading: true,
            child: _buildContent(SurveysPageData.placeholder),
          ),
        ViewStatus.success => _buildContent(_controller.data!),
      },
    );
  }

  // Título, subtítulo e as duas colunas (lado a lado só no desktop)
  Widget _buildContent(SurveysPageData data) {
    final main = _buildMain(data);
    final side = _buildSide(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(data.title, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.sm),
        Text(data.subtitle, style: AppTextStyles.body),
        const SizedBox(height: AppSpacing.lg),
        if (widget.screenSize == ScreenSize.desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: main),
              const SizedBox(width: AppSpacing.gutter),
              SizedBox(width: _sideWidth, child: side),
            ],
          )
        else ...[
          main,
          const SizedBox(height: AppSpacing.gutter),
          side,
        ],
      ],
    );
  }

  // Coluna principal: humor, clima + sugestões e pesquisas abertas
  Widget _buildMain(SurveysPageData data) {
    final labels = data.labels;
    final climate = ClimateSurveyCard(
      title: data.climate.title,
      question: data.climate.question,
      legend: data.climate.legend,
      scale: data.climate.scale,
      answerLabel: data.climate.answerLabel,
      answeredLabel: data.climate.answeredLabel,
      selectedScore: _controller.selectedScore,
      answered: data.climate.answered,
      canAnswer: _controller.canAnswer,
      isLoading: _controller.isAnswering,
      onSelectScore: _controller.selectScore,
      onAnswer: () => _onAnswer(labels),
    );
    final feedback = FeedbackFormCard(
      title: labels.feedbackTitle,
      subjectLabel: labels.subjectLabel,
      messageLabel: labels.messageLabel,
      anonymousLabel: labels.anonymousLabel,
      sendLabel: labels.sendLabel,
      subjectValidator: _controller.subjectValidator,
      messageValidator: _controller.messageValidator,
      isSending: _controller.isSending,
      onSend: (subject, message, anonymous) => _onSend(labels, subject, message, anonymous),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutter,
      children: [
        MoodBanner(
          title: labels.moodTitle,
          options: MoodOption.values,
          selected: _controller.selectedMood,
          onSelected: _onMood,
        ),
        // Abaixo de 700 px os dois cards ficam um embaixo do outro
        if (widget.screenSize == ScreenSize.mobile) ...[
          climate,
          feedback,
        ] else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: climate),
                const SizedBox(width: AppSpacing.gutter),
                Expanded(child: feedback),
              ],
            ),
          ),
        OpenSurveysCard(
          title: labels.openSurveysTitle,
          surveys: data.openSurveys,
          onOpen: (_) => _showSnack(labels.openingSurvey),
        ),
      ],
    );
  }

  // Coluna da direita: humor da semana e minhas sugestões
  Widget _buildSide(SurveysPageData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutter,
      children: [
        WeeklyMoodCard(title: data.labels.weeklyMoodTitle, distribution: data.weeklyMood),
        MySuggestionsCard(title: data.suggestionsTitle, suggestions: data.suggestions),
      ],
    );
  }
}
