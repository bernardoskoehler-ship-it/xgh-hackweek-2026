import 'mood_option.dart';

/// Registro do humor do dia.
abstract interface class MoodRecorder {
  Future<void> record(MoodOption mood);
}
