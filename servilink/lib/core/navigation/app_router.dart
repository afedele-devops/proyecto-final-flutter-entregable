import 'package:go_router/go_router.dart';

import 'package:servilink/core/navigation/auth_routes.dart';
import 'package:servilink/core/navigation/client_routes.dart';
import 'package:servilink/core/navigation/provider_routes.dart';

abstract final class AppRouter {
  static GoRouter create({
    String initialLocation = '/login',
    Object? initialExtra,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      initialExtra: initialExtra,
      routes: [
        ...AuthRoutes.routes,
        ...ClientRoutes.routes,
        ...ProviderRoutes.routes,
      ],
    );
  }
}
