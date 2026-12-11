import 'package:flutter/material.dart';

import '../../../core/layout/screen_size.dart';
import '../../../core/state/view_status.dart';
import '../../../design_system/nexus_design_system.dart';
import '../../../widgets/responsive_grid.dart';
import '../domain/culture_data.dart';
import '../domain/culture_repository.dart';
import 'culture_controller.dart';
import 'widgets/culture_contacts_card.dart';
import 'widgets/culture_header.dart';
import 'widgets/first_days_card.dart';
import 'widgets/mission_vision_card.dart';
import 'widgets/onboarding_guide_card.dart';
import 'widgets/onboarding_progress_card.dart';
import 'widgets/policies_card.dart';
import 'widgets/resources_card.dart';
import 'widgets/values_card.dart';

/// Conteúdo da página Cultura e onboarding. Recebe o repositório pelo
/// construtor (qualquer implementação) e a faixa de tela para a grade.
class CultureScreen extends StatefulWidget {
  const CultureScreen({super.key, required this.repository, required this.screenSize});

  final CultureRepository repository;
  final ScreenSize screenSize;

  @override
  State<CultureScreen> createState() => _CultureScreenState();
}

class _CultureScreenState extends State<CultureScreen> {
  late final _controller = CultureController(widget.repository);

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
            child: _buildContent(CultureData.placeholder, CultureData.placeholder.guide.steps, 0.5),
          ),
        ViewStatus.success => _buildContent(_controller.data!, _controller.steps, _controller.progress),
      },
    );
  }

  // Cabeçalho + grade de cards
  Widget _buildContent(CultureData data, List<OnboardingStep> steps, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CultureHeader(title: data.title, subtitle: data.subtitle),
        const SizedBox(height: AppSpacing.grid),
        ResponsiveGrid(columns: widget.screenSize.columns, items: _cards(data, steps, progress)),
      ],
    );
  }

  /// Cards da página, na ordem da grade. Card novo = widget novo nesta lista.
  List<GridItem> _cards(CultureData data, List<OnboardingStep> steps, double progress) {
    final size = widget.screenSize;
    void openDocument(Object _) => _showSnack(data.documentMessage);

    return [
      // Valores ocupa 2 colunas no desktop e a largura toda nas menores
      GridItem(
        span: size == ScreenSize.desktop ? 2 : size.columns,
        child: ValuesCard(title: data.values.title, values: data.values.items),
      ),
      GridItem(child: MissionVisionCard(section: data.missionVision)),
      GridItem(child: PoliciesCard(section: data.policies, onOpen: openDocument)),
      GridItem(
        child: OnboardingGuideCard(
          title: data.guide.title,
          doneLabel: data.guide.doneLabel,
          pendingLabel: data.guide.pendingLabel,
          steps: steps,
          onToggle: (step) => _controller.toggleStep(step.id),
        ),
      ),
      GridItem(child: ResourcesCard(section: data.resources, onOpen: openDocument)),
      GridItem(child: FirstDaysCard(section: data.firstDays)),
      GridItem(child: CultureContactsCard(section: data.contacts)),
      GridItem(
        child: OnboardingProgressCard(
          title: data.progress.title,
          label: data.progress.label,
          value: progress,
          nextStep: data.progress.nextStep,
          actionLabel: data.progress.actionLabel,
          onAction: () => _showSnack(data.progress.actionMessage),
        ),
      ),
    ];
  }
}
