import 'package:flutter/material.dart';

import '../../../core/layout/screen_size.dart';
import '../../../core/state/view_status.dart';
import '../../../design_system/nexus_design_system.dart';
import '../domain/news_page_data.dart';
import '../domain/news_publisher.dart';
import '../domain/news_repository.dart';
import 'news_controller.dart';
import 'widgets/birthdays_card.dart';
import 'widgets/category_filters.dart';
import 'widgets/events_card.dart';
import 'widgets/featured_news_card.dart';
import 'widgets/news_list_item.dart';
import 'widgets/publish_news_sheet.dart';

/// Conteúdo da página Mural corporativo. Recebe as abstrações de leitura e
/// publicação pelo construtor e a faixa de tela para o layout.
class NewsScreen extends StatefulWidget {
  const NewsScreen({
    super.key,
    required this.repository,
    required this.publisher,
    required this.screenSize,
  });

  final NewsRepository repository;
  final NewsPublisher publisher;
  final ScreenSize screenSize;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  /// Largura fixa da coluna da direita no desktop.
  static const _sideWidth = 310.0;

  late final _controller = NewsController(repository: widget.repository, publisher: widget.publisher);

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

  // Abre o formulário; ao publicar, avisa com SnackBar
  Future<void> _openPublishSheet(NewsLabels labels) async {
    final published = await NexusBottomSheet.show<bool>(
      context,
      title: 'Publicar notícia',
      child: PublishNewsSheet(
        categories: NewsCategory.publishableValues,
        titleValidator: _controller.titleValidator,
        messageValidator: _controller.messageValidator,
        onPublish: _controller.publish,
      ),
    );
    if (published == true && mounted) _showSnack(labels.published);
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
            child: _buildContent(NewsPageData.placeholder, NewsPageData.placeholder.news, showFeatured: true),
          ),
        ViewStatus.success => _buildContent(
            _controller.data!,
            _controller.visibleNews,
            showFeatured: _controller.showFeatured,
          ),
      },
    );
  }

  // Título, filtros e as duas colunas (lado a lado só no desktop)
  Widget _buildContent(NewsPageData data, List<NewsItem> news, {required bool showFeatured}) {
    final feed = _buildFeed(data, news, showFeatured: showFeatured);
    final side = _buildSide(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(data.title, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.md),
        CategoryFilters(
          categories: NewsCategory.values,
          selected: _controller.category,
          onSelected: _controller.selectCategory,
        ),
        const SizedBox(height: AppSpacing.gutter),
        if (widget.screenSize == ScreenSize.desktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: feed),
              const SizedBox(width: AppSpacing.gutter),
              SizedBox(width: _sideWidth, child: side),
            ],
          )
        else ...[
          feed,
          const SizedBox(height: AppSpacing.gutter),
          side,
        ],
      ],
    );
  }

  // Feed: destaque (só em "Todas") e itens do filtro atual
  Widget _buildFeed(NewsPageData data, List<NewsItem> news, {required bool showFeatured}) {
    void open() => _showSnack(data.labels.opening);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.grid,
      children: [
        if (showFeatured)
          FeaturedNewsCard(
            tag: data.labels.featured,
            title: data.featured.title,
            summary: data.featured.summary,
            actionLabel: data.labels.read,
            onRead: open,
          ),
        if (news.isEmpty && !showFeatured)
          NexusEmptyState(icon: Icons.newspaper_outlined, title: data.labels.empty),
        for (final item in news)
          NewsListItem(
            category: item.category.label,
            title: item.title,
            summary: item.summary,
            when: item.when,
            thumbnail: item.thumbnail,
            stacked: widget.screenSize == ScreenSize.mobile,
            onTap: open,
          ),
      ],
    );
  }

  // Coluna da direita: publicar, eventos e aniversariantes
  Widget _buildSide(NewsPageData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.gutter,
      children: [
        NexusButton(
          label: data.labels.publish,
          radius: AppRadius.tile,
          onPressed: () => _openPublishSheet(data.labels),
        ),
        EventsCard(title: data.eventsTitle, events: data.events),
        BirthdaysCard(title: data.birthdaysTitle, birthdays: data.birthdays),
      ],
    );
  }
}
