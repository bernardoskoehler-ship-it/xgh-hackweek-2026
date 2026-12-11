/// Textos da página que vêm da API (títulos, campos, avisos).
class SurveysLabels {
  const SurveysLabels({
    required this.moodTitle,
    required this.moodRecorded,
    required this.moodAlreadyRecorded,
    required this.feedbackTitle,
    required this.subjectLabel,
    required this.messageLabel,
    required this.anonymousLabel,
    required this.sendLabel,
    required this.feedbackSent,
    required this.openSurveysTitle,
    required this.openingSurvey,
    required this.answerSentTitle,
    required this.answerSentMessage,
    required this.weeklyMoodTitle,
  });

  factory SurveysLabels.fromJson(Map<String, dynamic> json) => SurveysLabels(
        moodTitle: json['moodTitle'] as String,
        moodRecorded: json['moodRecorded'] as String,
        moodAlreadyRecorded: json['moodAlreadyRecorded'] as String,
        feedbackTitle: json['feedbackTitle'] as String,
        subjectLabel: json['subjectLabel'] as String,
        messageLabel: json['messageLabel'] as String,
        anonymousLabel: json['anonymousLabel'] as String,
        sendLabel: json['sendLabel'] as String,
        feedbackSent: json['feedbackSent'] as String,
        openSurveysTitle: json['openSurveysTitle'] as String,
        openingSurvey: json['openingSurvey'] as String,
        answerSentTitle: json['answerSentTitle'] as String,
        answerSentMessage: json['answerSentMessage'] as String,
        weeklyMoodTitle: json['weeklyMoodTitle'] as String,
      );

  final String moodTitle;
  final String moodRecorded;
  final String moodAlreadyRecorded;
  final String feedbackTitle;
  final String subjectLabel;
  final String messageLabel;
  final String anonymousLabel;
  final String sendLabel;
  final String feedbackSent;
  final String openSurveysTitle;
  final String openingSurvey;
  final String answerSentTitle;
  final String answerSentMessage;
  final String weeklyMoodTitle;

  Map<String, dynamic> toJson() => {
        'moodTitle': moodTitle,
        'moodRecorded': moodRecorded,
        'moodAlreadyRecorded': moodAlreadyRecorded,
        'feedbackTitle': feedbackTitle,
        'subjectLabel': subjectLabel,
        'messageLabel': messageLabel,
        'anonymousLabel': anonymousLabel,
        'sendLabel': sendLabel,
        'feedbackSent': feedbackSent,
        'openSurveysTitle': openSurveysTitle,
        'openingSurvey': openingSurvey,
        'answerSentTitle': answerSentTitle,
        'answerSentMessage': answerSentMessage,
        'weeklyMoodTitle': weeklyMoodTitle,
      };
}
