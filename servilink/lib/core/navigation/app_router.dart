import 'package:go_router/go_router.dart';

import 'auth_routes.dart';
import 'client_routes.dart';
import 'provider_routes.dart';

abstract final class AppRouter {
  static GoRouter create() {
    return GoRouter(
      initialLocation: '/',
      routes: [
        ...AuthRoutes.routes,
        ...ClientRoutes.routes,
        ...ProviderRoutes.routes,
      ],
    );
  }
}
