import 'package:flutter/foundation.dart';

import '../../../core/network/api_error_message.dart';
import '../../../core/state/view_status.dart';
import '../../../core/validation/validator.dart';
import '../domain/feedback_draft.dart';
import '../domain/feedback_sender.dart';
import '../domain/mood_recorder.dart';
import '../domain/surveys_page_data.dart';
import '../domain/surveys_repository.dart';

/// Estado da página Pesquisas: carregamento, humor do dia, nota do clima e
/// envio de sugestões. Depende só das abstrações injetadas.
class SurveysController extends ChangeNotifier {
  SurveysController({
    required this._repository,
    required this._moodRecorder,
    required this._feedbackSender,
    this.authorName,
    this.subjectValidator = const RequiredValidator('Informe o assunto'),
    this.messageValidator = const ValidatorChain([
      RequiredValidator('Escreva sua mensagem'),
      MinLengthValidator(10, 'A mensagem deve ter 10 caracteres ou mais'),
    ]),
  });

  final SurveysRepository _repository;
  final MoodRecorder _moodRecorder;
  final FeedbackSender _feedbackSender;

  /// Nome de quem está logado (vai na sugestão quando não é anônima).
  final String? authorName;
  final Validator subjectValidator;
  final Validator messageValidator;

  ViewStatus _status = ViewStatus.initial;
  SurveysPageData? _data;
  String? _errorMessage;
  MoodOption? _selectedMood;
  bool _moodRecorded = false;
  int? _selectedScore;
  bool _isAnswering = false;
  bool _isSending = false;
  bool _disposed = false;

  ViewStatus get status => _status;
  SurveysPageData? get data => _data;
  String? get errorMessage => _errorMessage;
  MoodOption? get selectedMood => _selectedMood;
  int? get selectedScore => _selectedScore;
  bool get isAnswering => _isAnswering;
  bool get isSending => _isSending;
  bool get answered => _data?.climate.answered ?? false;

  /// "Responder" só fica habilitado com uma nota e antes de responder.
  bool get canAnswer => _selectedScore != null && !answered && !_isAnswering;

  Future<void> load() async {
    _status = ViewStatus.loading;
    _notify();
    try {
      _apply(await _repository.load());
      _status = ViewStatus.success;
    } catch (error) {
      _errorMessage = friendlyErrorMessage(error);
      _status = ViewStatus.error;
    }
    _notify();
  }

  /// Registra o humor uma vez. Devolve a mensagem para o SnackBar.
  Future<String> recordMood(MoodOption mood) async {
    final labels = _data!.labels;
    if (_moodRecorded) return labels.moodAlreadyRecorded;

    _selectedMood = mood;
    _moodRecorded = true;
    _notify();
    try {
      await _moodRecorder.record(mood);
      return labels.moodRecorded;
    } catch (error) {
      // Deu errado: libera para tentar de novo
      _selectedMood = null;
      _moodRecorded = false;
      _notify();
      return friendlyErrorMessage(error);
    }
  }

  /// Seleciona a nota (uma por vez), enquanto a pesquisa não foi respondida.
  void selectScore(int score) {
    if (answered) return;
    _selectedScore = score;
    _notify();
  }

  /// Envia a nota. Devolve null se deu certo, ou a mensagem de erro.
  Future<String?> answerClimate() async {
    if (!canAnswer) return null;
    _isAnswering = true;
    _notify();
    try {
      await _repository.answerSurvey(_data!.climate.id, _selectedScore!);
      await _refresh();
      return null;
    } catch (error) {
      return friendlyErrorMessage(error);
    } finally {
      _isAnswering = false;
      _notify();
    }
  }

  /// Envia a sugestão (sem nome se [anonymous]). Devolve null se deu certo.
  Future<String?> sendFeedback({required String subject, required String message, required bool anonymous}) async {
    if (_isSending) return null;
    final invalid = subjectValidator.validate(subject) ?? messageValidator.validate(message);
    if (invalid != null) return invalid;

    _isSending = true;
    _notify();
    try {
      await _feedbackSender.send(FeedbackDraft(
        subject: subject.trim(),
        message: message.trim(),
        anonymous: anonymous,
        authorName: anonymous ? null : authorName,
      ));
      // A lista "Minhas sugestões" vem de novo da API, já com a nova no topo
      await _refresh();
      return null;
    } catch (error) {
      return friendlyErrorMessage(error);
    } finally {
      _isSending = false;
      _notify();
    }
  }

  // Recarrega sem esqueleto; se falhar, mantém o que já está na tela
  Future<void> _refresh() async {
    try {
      _apply(await _repository.load());
    } catch (_) {}
  }

  void _apply(SurveysPageData data) {
    _data = data;
    if (data.moodToday != null) {
      _selectedMood = data.moodToday;
      _moodRecorded = true;
    }
    if (data.climate.answered) _selectedScore = data.climate.score;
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
