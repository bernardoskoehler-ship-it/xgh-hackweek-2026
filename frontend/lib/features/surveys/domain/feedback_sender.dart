import 'feedback_draft.dart';

/// Envio de sugestões e feedback.
abstract interface class FeedbackSender {
  Future<void> send(FeedbackDraft draft);
}
