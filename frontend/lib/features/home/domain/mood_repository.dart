/// Registro do humor do dia. Separado da Home para manter as interfaces pequenas.
abstract interface class MoodRepository {
  Future<void> register(String mood);
}
