import 'package:flutter/material.dart';

import '../../../core/layout/screen_size.dart';
import '../../../core/state/view_status.dart';
import '../../../design_system/nexus_design_system.dart';
import '../../../widgets/responsive_grid.dart';
import '../domain/track_enroller.dart';
import '../domain/tracks_page_data.dart';
import '../domain/tracks_repository.dart';
import '../domain/tracks_summary_calculator.dart';
import 'tracks_controller.dart';
import 'widgets/competencies_card.dart';
import 'widgets/continue_banner.dart';
import 'widgets/deadlines_card.dart';
import 'widgets/evolution_card.dart';
import 'widgets/summary_row.dart';
import 'widgets/track_card.dart';
import 'widgets/track_filters.dart';
import 'widgets/tracks_header.dart';

/// Conteúdo da página Trilhas de capacitação. Recebe as abstrações pelo
/// construtor e a faixa de tela para o layout.
class TracksScreen extends StatefulWidget {
  const TracksScreen({
    super.key,
    required this.repository,
    required this.enroller,
    required this.screenSize,
  });

  final TracksRepository repository;
  final TrackEnroller enroller;
  final ScreenSize screenSize;

  @override
  State<TracksScreen> createState() => _TracksScreenState();
}

class _TracksScreenState extends State<TracksScreen> {
  /// Largura fixa da coluna da direita no desktop.
  static const _sideWidth = 310.0;

  /// Largura mínima de um cartão de trilha na grade.
  static const _cardMinWidth = 240.0;

  static const _calculator = TracksSummaryCalculator();

  late final _controller = TracksController(repository: widget.repository, enroller: widget.enroller);

  bool get _isDesktop => widget.screenSize == ScreenSize.desktop;
  bool get _isMobile => widget.screenSize == ScreenSize.mobile;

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

  Future<void> _onStart(TrackItem track) async {
    final result = await _controller.start(track.id);
    if (mounted && result.error != null) _showSnack(result.error!);
  }

  // Avança um módulo; ao chegar em 100%, avisa que o certificado saiu
  Future<void> _onContinue(TracksLabels labels, TrackItem track) async {
    final result = await _controller.advance(track.id);
    if (!mounted) return;
    if (result.error != null) return _showSnack(result.error!);
    if (result.completed) {
      await NexusDialog.info(context, title: labels.completedTitle, message: labels.completedMessage);
    }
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
            child: _buildContent(
              TracksPageData.placeholder,
              _calculator.calculate(TracksPageData.placeholder),
              TracksPageData.placeholder.tracks,
            ),
          ),
        ViewStatus.success => _buildContent(_controller.data!, _controller.summary!, _controller.visibleTracks),
      },
    );
  }

  // Cabeçalho, resumo e as duas colunas (lado a lado só no desktop)
  Widget _buildContent(TracksPageData data, TracksSummary summary, List<TrackItem> tracks) {
    final labels = data.labels;
    final main = _buildMain(data, summary, tracks);
    final side = _buildSide(data, summary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TracksHeader(
          title: data.title,
          subtitle: data.subtitle,
          searchHint: labels.searchHint,
          onSearch: _controller.search,
        ),
        const SizedBox(height: AppSpacing.lg),
        SummaryRow(
          columns: _isMobile ? 2 : 4,
          items: [
            (label: labels.inProgressCard, value: '${summary.inProgress}', detail: labels.availableCount(summary.available)),
            (
              label: labels.completedCard,
              value: '${summary.completed}',
              detail: summary.completedTitles.isEmpty ? labels.noneCompleted : summary.completedTitles.join(', '),
            ),
            (label: labels.hoursCard, value: labels.hoursValue(summary.studyHours), detail: labels.hoursDetail),
            (
              label: labels.certificatesCard,
              value: '${summary.certificates}',
              detail: labels.certificatesDetail(summary.certificates),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutter),
        if (_isDesktop)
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

  // Faixa "Continue", filtros e a grade de trilhas
  Widget _buildMain(TracksPageData data, TracksSummary summary, List<TrackItem> tracks) {
    final labels = data.labels;
    final current = summary.continueTrack;
    final module = current?.currentModule;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutter,
      children: [
        if (current != null && module != null)
          ContinueBanner(
            eyebrow: labels.continueEyebrow,
            title: current.title,
            detail: labels.continueDetail(
              current: current.currentModuleIndex + 1,
              total: current.modules.length,
              module: module.title,
              minutes: module.minutes,
            ),
            value: current.fraction,
            buttonLabel: labels.continueButton,
            isLoading: _controller.busyTrackId == current.id,
            onContinue: () => _onContinue(labels, current),
          ),
        TrackFilters(
          selected: _controller.filter,
          onSelected: _controller.selectFilter,
          scrollable: _isMobile,
        ),
        if (tracks.isEmpty)
          NexusEmptyState(icon: Icons.filter_alt_off_outlined, title: labels.emptyFilter)
        else
          LayoutBuilder(builder: (context, constraints) => _buildGrid(labels, tracks, constraints.maxWidth)),
      ],
    );
  }

  // Colunas: o máximo da faixa de tela (3, 2 ou 1), limitado pela largura
  Widget _buildGrid(TracksLabels labels, List<TrackItem> tracks, double width) {
    final byWidth = ((width + AppSpacing.grid) / (_cardMinWidth + AppSpacing.grid)).floor().clamp(1, 3);
    final columns = byWidth < widget.screenSize.columns ? byWidth : widget.screenSize.columns;

    return ResponsiveGrid(
      columns: columns,
      stretchLastRow: false,
      items: [
        for (final track in tracks)
          GridItem(
            child: TrackCard(
              track: track,
              modulesLabel: labels.modulesCount(track.modules.length),
              progressLabel: labels.progress,
              completedLabel: labels.completed,
              startLabel: labels.start,
              continueLabel: labels.continueLabel,
              certificateLabel: labels.certificate,
              isLoading: _controller.busyTrackId == track.id,
              onStart: () => _onStart(track),
              onContinue: () => _onContinue(labels, track),
              onCertificate: () => _showSnack(labels.certificateMessage),
            ),
          ),
      ],
    );
  }

  // Coluna da direita: evolução (com competências) e próximos prazos
  Widget _buildSide(TracksPageData data, TracksSummary summary) {
    final labels = data.labels;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutter,
      children: [
        EvolutionCard(
          title: labels.evolutionTitle,
          value: summary.yearProgress / 100,
          text: labels.evolutionText(data.year),
          goal: labels.yearGoal(data.yearGoal),
          footer: CompetenciesSection(title: labels.competenciesTitle, competencies: data.competencies),
        ),
        DeadlinesCard(title: labels.deadlinesTitle, deadlines: data.deadlines),
      ],
    );
  }
}
