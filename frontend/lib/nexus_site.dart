import 'package:flutter/material.dart';

import 'core/navigation/app_routes.dart';
import 'design_system/nexus_design_system.dart';

/// Raiz do site: tema e rotas nomeadas (a URL do navegador define a página).
class NexusSite extends StatelessWidget {
  const NexusSite({super.key, required this.routes, this.initialRoute});

  final AppRoutes routes;

  /// Rota inicial; nulo = a URL aberta no navegador.
  final String? initialRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Sem "title": o título da aba vem de cada página (PageTitleObserver)
      theme: AppTheme.light,
      initialRoute: initialRoute,
      onGenerateRoute: routes.onGenerateRoute,
      onGenerateInitialRoutes: routes.onGenerateInitialRoutes,
      navigatorObservers: [routes.titleObserver],
    );
  }
}
