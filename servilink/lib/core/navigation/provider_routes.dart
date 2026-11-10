import 'package:go_router/go_router.dart';

import 'package:servilink/view/provider/provider_home_view.dart';
import 'package:servilink/core/navigation/route_names.dart';

abstract final class ProviderRoutes {
  static List<RouteBase> get routes => [
    GoRoute(
      path: RouteNames.providerHome,
      builder: (context, state) => const ProviderHomeView(),
    ),
  ];
}
