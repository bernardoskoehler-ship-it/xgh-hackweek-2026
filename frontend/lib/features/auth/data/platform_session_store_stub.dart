import '../domain/session_store.dart';
import 'memory_session_store.dart';

/// Fora do navegador a sessão fica só em memória.
SessionStore createPlatformSessionStore() => MemorySessionStore();
