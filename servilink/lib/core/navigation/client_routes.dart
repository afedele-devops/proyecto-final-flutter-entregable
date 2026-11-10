import 'package:go_router/go_router.dart';

import 'package:servilink/view/client/client_home_view.dart';
import 'package:servilink/core/navigation/route_names.dart';

abstract final class ClientRoutes {
  static List<RouteBase> get routes => [
    GoRoute(
      path: RouteNames.clientHome,
      builder: (context, state) => const ClientHomeView(),
    ),
  ];
}
