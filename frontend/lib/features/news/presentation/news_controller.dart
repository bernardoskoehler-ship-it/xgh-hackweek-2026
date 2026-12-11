import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../../../core/validation/validator.dart';
import '../domain/news_draft.dart';
import '../domain/news_page_data.dart';
import '../domain/news_publisher.dart';
import '../domain/news_repository.dart';

/// Estado do Mural: carregamento, filtro de categoria e publicação.
/// Depende só das abstrações [NewsRepository] e [NewsPublisher].
class NewsController extends ChangeNotifier {
  NewsController({
    required this._repository,
    required this._publisher,
    this.titleValidator = const RequiredValidator('Informe o título'),
    this.messageValidator = const RequiredValidator('Escreva a mensagem'),
  });

  final NewsRepository _repository;
  final NewsPublisher _publisher;
  final Validator titleValidator;
  final Validator messageValidator;

  ViewStatus _status = ViewStatus.initial;
  NewsPageData? _data;
  NewsCategory _category = NewsCategory.all;
  String? _errorMessage;
  bool _isPublishing = false;
  bool _disposed = false;

  ViewStatus get status => _status;
  NewsPageData? get data => _data;
  String? get errorMessage => _errorMessage;
  NewsCategory get category => _category;
  bool get isPublishing => _isPublishing;

  /// O destaque só aparece no filtro "Todas".
  bool get showFeatured => _category == NewsCategory.all;

  /// Notícias do feed no filtro atual.
  List<NewsItem> get visibleNews =>
      [for (final item in _data?.news ?? const <NewsItem>[]) if (_category.includes(item.category)) item];

  Future<void> load() async {
    _status = ViewStatus.loading;
    _notify();
    try {
      _data = await _repository.load();
      _status = ViewStatus.success;
    } catch (error) {
      _errorMessage = friendlyErrorMessage(error);
      _status = ViewStatus.error;
    }
    _notify();
  }

  void selectCategory(NewsCategory category) {
    if (category == _category) return;
    _category = category;
    _notify();
  }

  /// Publica a notícia. Devolve null se deu certo, ou a mensagem de erro.
  /// A notícia nova entra no topo do feed (e o filtro volta a mostrá-la).
  Future<String?> publish(NewsDraft draft) async {
    if (_isPublishing) return null;
    final invalid = titleValidator.validate(draft.title) ?? messageValidator.validate(draft.message);
    if (invalid != null) return invalid;

    _isPublishing = true;
    _notify();
    try {
      final item = await _publisher.publish(
        NewsDraft(title: draft.title.trim(), message: draft.message.trim(), category: draft.category),
      );
      _data = _data?.withNewsOnTop(item);
      if (!_category.includes(item.category)) _category = NewsCategory.all;
      return null;
    } catch (error) {
      return friendlyErrorMessage(error);
    } finally {
      _isPublishing = false;
      _notify();
    }
  }

  // Evita notificar depois que a página foi fechada
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
