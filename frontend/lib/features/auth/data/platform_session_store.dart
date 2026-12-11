/// Escolhe o SessionStore da plataforma: sessionStorage no navegador, memória fora dele.
library;

export 'platform_session_store_stub.dart'
    if (dart.library.js_interop) 'platform_session_store_web.dart';
