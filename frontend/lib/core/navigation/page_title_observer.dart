import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design_system/app_colors.dart';
import 'nexus_page_route.dart';

/// Atualiza o título da aba sempre que a página do topo muda.
/// Diálogos e outras rotas sem título são ignorados.
class PageTitleObserver extends NavigatorObserver {
  void _update(Route<dynamic>? route) {
    if (route is! NexusPageRoute) return;
    SystemChrome.setApplicationSwitcherDescription(
      ApplicationSwitcherDescription(label: route.pageTitle, primaryColor: AppColors.primary.toARGB32()),
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _update(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _update(previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _update(newRoute);
}
