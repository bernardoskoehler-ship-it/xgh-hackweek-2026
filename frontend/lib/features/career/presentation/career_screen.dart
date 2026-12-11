import 'package:flutter/material.dart';

import '../../../core/layout/screen_size.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/state/view_status.dart';
import '../../../design_system/nexus_design_system.dart';
import '../domain/career_page_data.dart';
import '../domain/career_repository.dart';
import '../domain/pdi_updater.dart';
import 'career_controller.dart';
import 'widgets/active_tracks_card.dart';
import 'widgets/career_path_card.dart';
import 'widgets/career_step_details.dart';
import 'widgets/certificates_card.dart';
import 'widgets/competencies_card.dart';
import 'widgets/feedbacks_card.dart';
import 'widgets/next_level_card.dart';
import 'widgets/org_position_card.dart';
import 'widgets/pdi_card.dart';
import 'widgets/pdi_goal_sheet.dart';
import 'widgets/profile_header.dart';

/// Conteúdo da página PDI. Recebe as abstrações pelo construtor e a faixa
/// de tela para o layout. Começa pelo cartão do perfil (sem título grande).
class CareerScreen extends StatefulWidget {
  const CareerScreen({
    super.key,
    required this.repository,
    required this.pdiUpdater,
    required this.screenSize,
  });

  final CareerRepository repository;
  final PdiUpdater pdiUpdater;
  final ScreenSize screenSize;

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  /// Largura fixa da coluna da direita no desktop.
  static const _sideWidth = 280.0;

  late final _controller = CareerController(repository: widget.repository, pdiUpdater: widget.pdiUpdater);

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

  void _openStep(CareerStep step) =>
      NexusBottomSheet.show<void>(context, child: CareerStepDetails(step: step));

  // Edita o status; ao salvar, o sheet fecha e aparece o aviso
  Future<void> _openGoal(CareerLabels labels, PdiGoal goal) async {
    final saved = await NexusBottomSheet.show<bool>(
      context,
      child: PdiGoalSheet(
        goal: goal,
        deadline: labels.deadline(goal.deadline),
        statusLabel: labels.statusLabel,
        saveLabel: labels.save,
        onSave: (status) => _controller.updateGoal(goal.id, status),
      ),
    );
    if (mounted && saved == true) _showSnack(labels.pdiUpdated);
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
            child: _buildContent(CareerPageData.placeholder),
          ),
        ViewStatus.success => _buildContent(_controller.data!),
      },
    );
  }

  // Perfil e as duas colunas (lado a lado só no desktop)
  Widget _buildContent(CareerPageData data) {
    final labels = data.labels;
    final main = _buildMain(data);
    final side = _buildSide(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileHeader(
          profile: data.profile,
          managerLabel: labels.manager,
          sinceLabel: labels.since,
          levelLabel: labels.level,
          editLabel: labels.editProfile,
          onEdit: () => _showSnack(labels.editMessage),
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

  // Coluna principal: caminho de carreira, posição na organização e PDI
  Widget _buildMain(CareerPageData data) {
    final labels = data.labels;
    final next = data.nextStep;
    final manager = data.org.manager;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutter,
      children: [
        CareerPathCard(
          title: labels.careerPathTitle,
          trailing: labels.careerTrack(data.careerTrack),
          steps: data.steps,
          vertical: _isMobile,
          onStepTap: _openStep,
          footer: next == null
              ? null
              : NextLevelCard(
                  title: labels.nextLevelTitle(next.role),
                  requirements: data.requirements,
                  columns: _isMobile ? 1 : 2,
                ),
        ),
        OrgPositionCard(
          title: labels.orgTitle,
          org: data.org,
          youLabel: labels.you,
          summary: manager == null
              ? ''
              : labels.orgSummary(
                  manager: manager.name,
                  peers: data.org.peers.length,
                  team: data.org.me.department.label,
                ),
          onPersonTap: (person) => _showSnack('${person.name} · ${person.role}'),
        ),
        PdiCard(
          title: labels.pdiTitle,
          trailing: labels.pdiCycle(data.pdiCycle),
          goals: data.pdi,
          deadlineText: labels.deadline,
          onGoalTap: (goal) => _openGoal(labels, goal),
        ),
      ],
    );
  }

  // Coluna da direita: trilhas, competências, feedbacks e certificados
  Widget _buildSide(CareerPageData data) {
    final labels = data.labels;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutter,
      children: [
        ActiveTracksCard(
          title: labels.tracksTitle,
          tracks: data.tracks,
          emptyLabel: labels.noTracks,
          linkLabel: labels.allTracks,
          onSeeAll: () => Navigator.pushNamed(context, AppRoutes.tracks),
        ),
        CompetenciesCard(title: labels.competenciesTitle, competencies: data.competencies),
        FeedbacksCard(title: labels.feedbacksTitle, feedbacks: data.feedbacks),
        CertificatesCard(title: labels.certificatesTitle, certificates: data.certificates),
      ],
    );
  }
}
