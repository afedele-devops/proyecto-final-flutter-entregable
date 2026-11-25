import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:servilink/core/model/profile_model.dart';

import 'package:servilink/view/provider/provider_home_view.dart';
import 'package:servilink/view/provider/provider_service_orders_view.dart';
import 'package:servilink/view/provider/provider_service_order_detail_view.dart';
import 'package:servilink/view/provider/provider_history_view.dart';
import 'package:servilink/view/provider/provider_profile_view.dart';
import 'package:servilink/view/client/provider_reviews_view.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/view/shared/authenticated_profile_loader.dart';

abstract final class ProviderRoutes {
  static List<RouteBase> get routes => [
    GoRoute(
      path: RouteNames.providerHome,
      builder: (context, state) => AuthenticatedProfileLoader(
        initialProfile: state.extra is ProfileModel
            ? state.extra as ProfileModel
            : null,
        builder: (profile) => ProviderHomeView(profile: profile),
      ),
    ),
    GoRoute(
      path: RouteNames.providerServiceOrders,
      builder: (context, state) {
        final extra = state.extra;
        final data = extra is Map<String, dynamic> ? extra : const {};
        return AuthenticatedProfileLoader(
          initialProfile: extra is ProfileModel
              ? extra
              : data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => ProviderServiceOrdersView(
            profile: profile,
            initialStatus: data['status'] as String? ?? 'PENDING',
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.providerHistory,
      builder: (context, state) => AuthenticatedProfileLoader(
        initialProfile: state.extra is ProfileModel
            ? state.extra as ProfileModel
            : null,
        builder: (profile) => ProviderHistoryView(profile: profile),
      ),
    ),
    GoRoute(
      path: RouteNames.providerProfile,
      builder: (context, state) => AuthenticatedProfileLoader(
        initialProfile: state.extra is ProfileModel
            ? state.extra as ProfileModel
            : null,
        builder: (profile) => ProviderProfileView(profile: profile),
      ),
    ),
    GoRoute(
      path: RouteNames.providerServiceOrderDetail,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic> ||
            data['request'] is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('No se encontró la solicitud.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => ProviderServiceOrderDetailView(
            request: data['request'] as Map<String, dynamic>,
            profile: profile,
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.providerRatings,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic> ||
            data['provider'] is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('No se pudieron cargar tus reseñas.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => ProviderReviewsView(
            provider: data['provider'] as Map<String, dynamic>,
            profile: profile,
            title: 'Mis reseñas',
            isProviderView: true,
          ),
        );
      },
    ),
  ];
}
