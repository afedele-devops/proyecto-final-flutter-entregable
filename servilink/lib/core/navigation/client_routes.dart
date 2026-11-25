import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/model/specialty_model.dart';

import 'package:servilink/view/client/client_home_view.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/view/shared/authenticated_profile_loader.dart';
import 'package:servilink/view/client/provider_list_view.dart';
import 'package:servilink/view/client/provider_detail_view.dart';
import 'package:servilink/view/client/provider_reviews_view.dart';
import 'package:servilink/view/client/create_service_order_view.dart';
import 'package:servilink/view/client/client_service_orders_view.dart';
import 'package:servilink/view/client/client_service_order_detail_view.dart';
import 'package:servilink/view/client/rating_view.dart';
import 'package:servilink/view/client/client_profile_view.dart';
import 'package:servilink/view/client/client_contracted_history_view.dart';

abstract final class ClientRoutes {
  static List<RouteBase> get routes => [
    GoRoute(
      path: RouteNames.clientHome,
      builder: (context, state) => AuthenticatedProfileLoader(
        initialProfile: state.extra is ProfileModel
            ? state.extra as ProfileModel
            : null,
        builder: (profile) => ClientHomeView(profile: profile),
      ),
    ),
    GoRoute(
      path: RouteNames.clientContractedHistory,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('No se encontró el historial.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => ClientContractedHistoryView(
            profile: profile,
            section: data['section'] as String? ?? 'providers',
            specialties:
                (data['specialties'] as List<SpecialtyModel>?) ??
                const <SpecialtyModel>[],
            providers:
                (data['providers'] as List<Map<String, dynamic>>?) ??
                const <Map<String, dynamic>>[],
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.clientProviders,
      builder: (context, state) {
        final extra = state.extra;
        final data = extra is Map<String, dynamic> ? extra : null;
        final initialProfile = extra is ProfileModel
            ? extra
            : data?['profile'] is ProfileModel
            ? data!['profile'] as ProfileModel
            : null;
        final specialty = data?['specialty'] as String?;
        return AuthenticatedProfileLoader(
          initialProfile: initialProfile,
          builder: (profile) =>
              ProviderListView(profile: profile, initialSpecialty: specialty),
        );
      },
    ),
    GoRoute(
      path: RouteNames.clientProviderDetail,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('No se encontró el profesional.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: null,
          builder: (profile) =>
              ProviderDetailView(provider: data, profile: profile),
        );
      },
    ),
    GoRoute(
      path: RouteNames.clientProviderReviews,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic> ||
            data['provider'] is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('No se encontró el profesional.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => ProviderReviewsView(
            provider: data['provider'] as Map<String, dynamic>,
            profile: profile,
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.clientCreateServiceOrder,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('Faltan los datos del profesional.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => CreateServiceOrderView(
            provider: data['provider'] as Map<String, dynamic>,
            profile: profile,
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.clientServiceOrders,
      builder: (context, state) => AuthenticatedProfileLoader(
        initialProfile: state.extra is ProfileModel
            ? state.extra as ProfileModel
            : null,
        builder: (profile) => ClientServiceOrdersView(profile: profile),
      ),
    ),
    GoRoute(
      path: RouteNames.clientServiceOrderDetail,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('No se encontró la solicitud.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => ClientServiceOrderDetailView(
            request: data['request'] as Map<String, dynamic>,
            profile: profile,
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.clientRateServiceOrder,
      builder: (context, state) {
        final data = state.extra;
        if (data is! Map<String, dynamic>) {
          return const Scaffold(
            body: Center(child: Text('No se encontró la solicitud.')),
          );
        }
        return AuthenticatedProfileLoader(
          initialProfile: data['profile'] is ProfileModel
              ? data['profile'] as ProfileModel
              : null,
          builder: (profile) => RatingView(
            request: data['request'] as Map<String, dynamic>,
            profile: profile,
          ),
        );
      },
    ),
    GoRoute(
      path: RouteNames.clientProfile,
      builder: (context, state) => AuthenticatedProfileLoader(
        initialProfile: state.extra is ProfileModel
            ? state.extra as ProfileModel
            : null,
        builder: (profile) => ClientProfileView(profile: profile),
      ),
    ),
  ];
}
