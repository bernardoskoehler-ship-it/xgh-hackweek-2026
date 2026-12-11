import 'package:flutter/material.dart';

import '../../../core/layout/screen_size.dart';
import '../../../core/navigation/app_routes.dart';
import '../../../core/state/view_status.dart';
import '../../../design_system/nexus_design_system.dart';
import '../../../widgets/responsive_grid.dart';
import '../domain/home_repository.dart';
import '../domain/home_summary.dart';
import '../domain/mood_repository.dart';
import 'home_controller.dart';
import 'widgets/agenda_card.dart';
import 'widgets/birthdays_card.dart';
import 'widgets/contacts_card.dart';
import 'widgets/mood_card.dart';
import 'widgets/news_card.dart';
import 'widgets/pending_card.dart';
import 'widgets/progress_card.dart';
import 'widgets/welcome_header.dart';

/// Conteúdo da página Início. Recebe os repositórios pelo construtor
/// (qualquer implementação) e a faixa de tela para montar a grade.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.homeRepository,
    required this.moodRepository,
    required this.screenSize,
  });

  final HomeRepository homeRepository;
  final MoodRepository moodRepository;
  final ScreenSize screenSize;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _controller = HomeController(
    homeRepository: widget.homeRepository,
    moodRepository: widget.moodRepository,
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

  // Registra o humor e confirma (ou explica o erro) com um SnackBar
  Future<void> _onMoodSelected(String mood) async {
    final error = await _controller.selectMood(mood);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? 'Humor registrado')));
  }

  void _open(String route) => Navigator.pushNamed(context, route);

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
            child: _buildContent(HomeSummary.placeholder),
          ),
        ViewStatus.success => _buildContent(_controller.summary!),
      },
    );
  }

  // Cabeçalho + grade de cards; só repassa a cada card o que ele precisa
  Widget _buildContent(HomeSummary data) {
    final size = widget.screenSize;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WelcomeHeader(userName: data.userName, role: data.role, team: data.team),
        const SizedBox(height: AppSpacing.grid),
        ResponsiveGrid(
          columns: size.columns,
          items: [
            GridItem(
              child: MoodCard(
                moods: data.moods,
                selected: _controller.selectedMood,
                onSelected: _onMoodSelected,
              ),
            ),
            GridItem(
              child: ProgressCard(
                title: 'Onboarding',
                label: data.onboarding.label,
                value: data.onboarding.value,
                nextStep: data.onboarding.nextStep,
                actionLabel: 'Continuar onboarding',
                onAction: () => _open(AppRoutes.culture),
              ),
            ),
            GridItem(
              child: ProgressCard(
                title: 'Minha trilha',
                label: data.track.label,
                value: data.track.value,
                nextStep: data.track.nextStep,
                actionLabel: 'Continuar trilha',
                onAction: () => _open(AppRoutes.tracks),
              ),
            ),
            // Notícias ocupa 2 colunas no desktop e a largura toda nas menores
            GridItem(
              span: size == ScreenSize.desktop ? 2 : size.columns,
              child: NewsCard(items: data.news, onSeeAll: () => _open(AppRoutes.news)),
            ),
            GridItem(child: ContactsCard(items: data.contacts)),
            GridItem(child: AgendaCard(items: data.agenda)),
            GridItem(child: PendingCard(items: data.pending)),
            GridItem(child: BirthdaysCard(items: data.birthdays)),
          ],
        ),
      ],
    );
  }
}
