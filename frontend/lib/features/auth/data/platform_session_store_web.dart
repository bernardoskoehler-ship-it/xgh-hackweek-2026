import '../domain/session_store.dart';
import 'browser_session_store.dart';

/// No navegador a sessão vai para o sessionStorage.
SessionStore createPlatformSessionStore() => const BrowserSessionStore();
