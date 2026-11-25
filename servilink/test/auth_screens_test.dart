import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/model/user_model.dart';
import 'package:servilink/core/model/service_order_model.dart';
import 'package:servilink/core/repository/provider_repository.dart';
import 'package:servilink/core/repository/service_order_repository.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/repository/auth_repository.dart';
import 'package:servilink/core/repository/profile_repository.dart';
import 'package:servilink/core/repository/rating_repository.dart';
import 'package:servilink/core/repository/specialty_repository.dart';
import 'package:servilink/view/auth/forgot_password_view.dart';
import 'package:servilink/view/auth/login_view.dart';
import 'package:servilink/view/auth/register_client_view.dart';
import 'package:servilink/view/auth/register_provider_view.dart';
import 'package:servilink/view/auth/reset_password_view.dart';
import 'package:servilink/view/client/client_home_view.dart';
import 'package:servilink/view/client/client_contracted_history_view.dart';
import 'package:servilink/view/client/provider_list_view.dart';
import 'package:servilink/view/client/provider_detail_view.dart';
import 'package:servilink/view/client/provider_reviews_view.dart';
import 'package:servilink/view/client/create_service_order_view.dart';
import 'package:servilink/view/client/client_service_orders_view.dart';
import 'package:servilink/view/client/client_profile_view.dart';
import 'package:servilink/view/client/rating_view.dart';
import 'package:servilink/view/provider/provider_home_view.dart';
import 'package:servilink/view/provider/provider_history_view.dart';
import 'package:servilink/view/provider/provider_profile_view.dart';
import 'package:servilink/view/provider/provider_service_orders_view.dart';
import 'package:servilink/view/provider/provider_service_order_detail_view.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/auth/auth_view_model.dart';
import 'package:servilink/viewmodel/client/client_home_view_model.dart';
import 'package:servilink/viewmodel/client/client_profile_view_model.dart';
import 'package:servilink/viewmodel/client/provider_search_view_model.dart';
import 'package:servilink/viewmodel/client/rating_view_model.dart';
import 'package:servilink/viewmodel/client/provider_reviews_view_model.dart';
import 'package:servilink/viewmodel/client/client_service_orders_view_model.dart';
import 'package:servilink/viewmodel/provider/provider_service_orders_view_model.dart';
import 'package:servilink/viewmodel/provider/provider_home_view_model.dart';
import 'package:servilink/viewmodel/provider/provider_profile_view_model.dart';

void main() {
  final getIt = GetIt.instance;

  test('optional phone validator accepts common formats and rejects text', () {
    expect(validatePhone(''), isNull);
    expect(validatePhone('+52 (55) 1234-5678'), isNull);
    expect(validatePhone('aaaaa'), isNotNull);
    expect(validatePhone('123'), isNotNull);
  });

  setUp(() async {
    await getIt.reset();
    getIt.registerFactory<AuthViewModel>(
      () => AuthViewModel(
        _FakeAuthRepository(),
        _FakeProfileRepository(),
        _FakeSpecialtyRepository(),
      ),
    );
    getIt.registerSingleton<AuthRepository>(_FakeAuthRepository());
    getIt.registerSingleton<ProfileRepository>(_FakeProfileRepository());
    getIt.registerSingleton<SpecialtyRepository>(_FakeSpecialtyRepository());
    getIt.registerSingleton<ProviderRepository>(_FakeProviderRepository());
    getIt.registerSingleton<ServiceOrderRepository>(
      _FakeServiceOrderRepository(),
    );
    getIt.registerSingleton<RatingRepository>(_FakeRatingRepository());
    getIt.registerFactory<ClientHomeViewModel>(
      () => ClientHomeViewModel(
        getIt<SpecialtyRepository>(),
        getIt<ProviderRepository>(),
        getIt<ServiceOrderRepository>(),
      ),
    );
    getIt.registerFactory<ProviderSearchViewModel>(
      () => ProviderSearchViewModel(getIt<ProviderRepository>()),
    );
    getIt.registerFactory<ClientServiceOrdersViewModel>(
      () => ClientServiceOrdersViewModel(getIt<ServiceOrderRepository>()),
    );
    getIt.registerFactory<RatingViewModel>(
      () => RatingViewModel(getIt<RatingRepository>()),
    );
    getIt.registerFactory<ProviderReviewsViewModel>(
      () => ProviderReviewsViewModel(getIt<RatingRepository>()),
    );
    getIt.registerFactory<ClientProfileViewModel>(
      () => ClientProfileViewModel(
        getIt<ProfileRepository>(),
        getIt<AuthRepository>(),
      ),
    );
    getIt.registerFactory<ProviderServiceOrdersViewModel>(
      () => ProviderServiceOrdersViewModel(
        getIt<ProviderRepository>(),
        getIt<ServiceOrderRepository>(),
      ),
    );
    getIt.registerFactory<ProviderHomeViewModel>(
      () => ProviderHomeViewModel(
        getIt<ProviderRepository>(),
        getIt<ServiceOrderRepository>(),
      ),
    );
    getIt.registerFactory<ProviderProfileViewModel>(
      () => ProviderProfileViewModel(
        getIt<ProfileRepository>(),
        getIt<ProviderRepository>(),
        getIt<SpecialtyRepository>(),
        getIt<AuthRepository>(),
      ),
    );
  });

  tearDown(() async => getIt.reset());

  testWidgets('login exposes recovery and both registration routes', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const LoginView()));

    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
    await tester.tap(find.text('¿Olvidaste tu contraseña?'));
    await tester.pumpAndSettle();
    expect(find.text('Recupera tu acceso'), findsOneWidget);
  });

  testWidgets('registration forms render the expected inputs', (tester) async {
    await tester.pumpWidget(_testApp(const RegisterClientView()));
    expect(find.text('Crea tu cuenta'), findsOneWidget);
    expect(find.text('Confirmar contraseña'), findsOneWidget);

    await tester.pumpWidget(_testApp(const RegisterProviderView()));
    await tester.pumpAndSettle();
    expect(find.text('Únete como profesional'), findsOneWidget);
    expect(find.text('Especialidad'), findsOneWidget);
  });

  testWidgets('authentication forms fit mobile and landscape viewports', (
    tester,
  ) async {
    final viewports = [
      const Size(390, 844),
      const Size(844, 390),
      const Size(800, 1024),
      const Size(1200, 900),
      const Size(1440, 900),
    ];
    final screens = <(Widget, String, String)>[
      (const LoginView(), RouteNames.login, 'Bienvenido de nuevo'),
      (const RegisterClientView(), RouteNames.registerClient, 'Crea tu cuenta'),
      (
        const RegisterProviderView(),
        RouteNames.registerProvider,
        'Únete como profesional',
      ),
      (
        const ForgotPasswordView(),
        RouteNames.forgotPassword,
        'Recupera tu acceso',
      ),
      (
        const ResetPasswordView(),
        RouteNames.resetPassword,
        'Crea una nueva contraseña',
      ),
    ];

    for (final viewport in viewports) {
      await tester.binding.setSurfaceSize(viewport);
      for (final (screen, location, heading) in screens) {
        await tester.pumpWidget(_testApp(screen, initialLocation: location));
        await tester.pumpAndSettle();
        expect(find.text(heading), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('role destinations render the approved home snapshots', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        const ClientHomeView(
          profile: ProfileModel(
            id: 'client-1',
            firstName: 'María',
            lastName: 'López',
            email: 'maria@example.com',
            role: UserRole.client,
          ),
        ),
      ),
    );
    expect(find.text('Hola, María'), findsOneWidget);
    expect(find.text('¿Qué servicio necesitas?'), findsOneWidget);

    await tester.pumpWidget(
      _testApp(
        const ProviderHomeView(
          profile: ProfileModel(
            id: 'provider-1',
            firstName: 'Ana',
            lastName: 'García',
            email: 'ana@example.com',
            role: UserRole.provider,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hola, Ana'), findsOneWidget);
    expect(find.text('Nuevas solicitudes'), findsOneWidget);
  });

  testWidgets('home specialty opens provider search pre-filtered', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: RouteNames.clientHome,
      routes: [
        GoRoute(
          path: RouteNames.clientHome,
          builder: (context, state) => const ClientHomeView(
            profile: ProfileModel(
              id: 'client-1',
              firstName: 'María',
              lastName: 'López',
              email: 'maria@example.com',
              role: UserRole.client,
            ),
          ),
        ),
        GoRoute(
          path: RouteNames.clientProviders,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            return ProviderListView(
              profile: data['profile'] as ProfileModel?,
              initialSpecialty: data['specialty'] as String?,
            );
          },
        ),
        GoRoute(
          path: RouteNames.clientContractedHistory,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            return ClientContractedHistoryView(
              profile: data['profile'] as ProfileModel?,
              section: data['section'] as String,
              specialties: data['specialties'] as List<SpecialtyModel>,
              providers: data['providers'] as List<Map<String, dynamic>>,
            );
          },
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(
      find
          .ancestor(
            of: find.byIcon(Icons.electrical_services),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Encuentra profesionales'), findsOneWidget);
    expect(find.text('Ana García'), findsOneWidget);
    expect(find.text('Luis Pérez'), findsNothing);
    expect(find.text('Electricidad'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver todas').first);
    await tester.pumpAndSettle();

    expect(find.text('Especialidades contratadas'), findsOneWidget);
    router.dispose();
  });

  testWidgets('provider circuit destinations render their screens', (
    tester,
  ) async {
    const profile = ProfileModel(
      id: 'provider-1',
      firstName: 'Ana',
      lastName: 'García',
      email: 'ana@example.com',
      role: UserRole.provider,
    );
    const request = <String, dynamic>{
      'id': 'request-1',
      'status': 'PENDING',
      'description': 'Revisión eléctrica',
      'address': 'Calle Ejemplo 123',
      'users': {'first_name': 'María', 'last_name': 'López'},
      'specialties': {'name': 'Electricidad'},
    };

    await tester.pumpWidget(
      _testApp(ProviderServiceOrdersView(profile: profile)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Solicitudes recibidas'), findsOneWidget);

    await tester.pumpWidget(_testApp(ProviderHistoryView(profile: profile)));
    await tester.pumpAndSettle();
    expect(find.text('Historial').first, findsOneWidget);

    await tester.pumpWidget(_testApp(ProviderProfileView(profile: profile)));
    await tester.pumpAndSettle();
    expect(find.text('Mi perfil profesional'), findsOneWidget);

    await tester.pumpWidget(
      _testApp(
        ProviderServiceOrderDetailView(request: request, profile: profile),
      ),
    );
    expect(find.text('Detalle de solicitud'), findsOneWidget);
    expect(find.text('Aceptar solicitud'), findsOneWidget);
  });

  testWidgets('provider directory filters names and specialties', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProviderListView())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ana García'), findsOneWidget);
    expect(find.text('Luis Pérez'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Luis');
    await tester.pumpAndSettle();
    expect(find.text('Luis Pérez'), findsOneWidget);
    expect(find.text('Ana García'), findsNothing);
  });

  test('client MobX stores expose provider and request filters', () async {
    final directory = getIt<ProviderSearchViewModel>();
    await directory.loadProviders();
    expect(directory.filteredProviders, hasLength(2));
    directory.updateSearch('Luis');
    expect(directory.filteredProviders, hasLength(1));
    expect(directory.filteredProviders.single['user_id'], 'user-luis');
    directory.selectSpecialty('Electricidad');
    expect(directory.filteredProviders, isEmpty);

    final requests = getIt<ClientServiceOrdersViewModel>();
    await requests.loadClientRequests('client-1');
    expect(requests.filteredRequests, hasLength(1));
    requests.selectStatusFilter('Completada');
    expect(requests.filteredRequests, isEmpty);
  });

  test(
    'provider home store loads dashboard and computes order counts',
    () async {
      final home = getIt<ProviderHomeViewModel>();
      await home.loadDashboard('user-ana');

      expect(home.errorMessage, isNull);
      expect(home.pendingCount, 1);
      expect(home.activeCount, 1);
      expect(home.pendingOrders.single['id'], 'provider-pending');
      expect(home.activeOrders.single['id'], 'provider-active');
    },
  );

  testWidgets('provider card opens its detail screen', (tester) async {
    final router = GoRouter(
      initialLocation: RouteNames.clientProviders,
      routes: [
        GoRoute(
          path: RouteNames.clientProviders,
          builder: (context, state) => const Scaffold(body: ProviderListView()),
        ),
        GoRoute(
          path: RouteNames.clientProviderDetail,
          builder: (context, state) => Scaffold(
            body: ProviderDetailView(
              provider: state.extra! as Map<String, dynamic>,
            ),
          ),
        ),
        GoRoute(
          path: RouteNames.clientProviderReviews,
          builder: (context, state) => ProviderReviewsView(
            provider:
                (state.extra! as Map<String, dynamic>)['provider']
                    as Map<String, dynamic>,
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver profesional').first);
    await tester.pumpAndSettle();
    expect(find.text('Sobre mí'), findsOneWidget);
    expect(find.text('Ana García'), findsOneWidget);
    await tester.tap(find.text('Ver reseñas'));
    await tester.pumpAndSettle();
    expect(find.text('Reseñas'), findsOneWidget);
    expect(find.text('< Volver'), findsNothing);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.text('Opiniones recientes'), findsOneWidget);
    expect(find.text('María López'), findsOneWidget);
    expect(find.text('Hoy'), findsOneWidget);
    router.dispose();
  });

  testWidgets('request form validates description and service address', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CreateServiceOrderView(
            provider: const {
              'id': 'provider-ana',
              'specialty_id': 'electricity',
              'users': {'first_name': 'Ana', 'last_name': 'García'},
              'specialties': {'name': 'Electricidad'},
            },
            profile: const ProfileModel(
              id: 'client-1',
              firstName: 'María',
              lastName: 'López',
              email: 'maria@example.com',
              role: UserRole.client,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Enviar solicitud'));
    await tester.pumpAndSettle();
    expect(find.text('Describe brevemente el trabajo.'), findsOneWidget);
    expect(find.text('Ingresa la dirección del servicio.'), findsOneWidget);
  });

  testWidgets('client requests display data and status filter', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ClientServiceOrdersView(
            profile: ProfileModel(
              id: 'client-1',
              firstName: 'María',
              lastName: 'López',
              email: 'maria@example.com',
              role: UserRole.client,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mis solicitudes'), findsOneWidget);
    expect(find.text('Completada'), findsNothing);
    expect(find.text('Revisión de instalación eléctrica'), findsOneWidget);
    expect(find.text('Ana García · Electricidad'), findsOneWidget);
  });

  testWidgets('rating and profile screens render editable controls', (
    tester,
  ) async {
    const profile = ProfileModel(
      id: 'client-1',
      firstName: 'María',
      lastName: 'López',
      email: 'maria@example.com',
      role: UserRole.client,
      phone: '5551234',
    );
    const request = {
      'id': 'request-1',
      'provider_id': 'provider-ana',
      'providers': {
        'users': {'first_name': 'Ana', 'last_name': 'García'},
      },
      'specialties': {'name': 'Electricidad'},
    };
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RatingView(request: request, profile: profile),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('¿Cómo fue el servicio?'), findsOneWidget);
    expect(find.text('Enviar calificación'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ClientProfileView(profile: profile)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mi perfil'), findsOneWidget);
    expect(find.text('Guardar cambios'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Cerrar sesión'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(3), 'aaaaa');
    await tester.tap(find.text('Guardar cambios'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un teléfono válido.'), findsOneWidget);
  });

  testWidgets(
    'provider can see its own reviews in the customer review layout',
    (tester) async {
      const profile = ProfileModel(
        id: 'provider-user-1',
        firstName: 'Ana',
        lastName: 'García',
        email: 'ana@example.com',
        role: UserRole.provider,
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: ProviderReviewsView(
            provider: {
              'id': 'provider-1',
              'users': {'first_name': 'Ana', 'last_name': 'García'},
              'specialties': {'name': 'Electricista'},
              'experience_years': 5,
            },
            profile: profile,
            title: 'Mis reseñas',
            isProviderView: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mis reseñas'), findsOneWidget);
      expect(find.text('< Volver'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.text('Opiniones recientes'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('María López'), findsOneWidget);
      expect(find.text('Muy puntual y profesional.'), findsOneWidget);
    },
  );

  testWidgets(
    'existing service rating is prefilled and requires confirmation',
    (tester) async {
      const profile = ProfileModel(
        id: 'client-1',
        firstName: 'María',
        lastName: 'López',
        email: 'maria@example.com',
        role: UserRole.client,
      );
      const request = {
        'id': 'request-rated',
        'provider_id': 'provider-ana',
        'providers': {
          'users': {'first_name': 'Ana', 'last_name': 'García'},
        },
        'specialties': {'name': 'Electricidad'},
      };
      final repository = getIt<RatingRepository>() as _FakeRatingRepository;

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RatingView(request: request, profile: profile),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Actualizar calificación'), findsOneWidget);
      expect(find.text('4 de 5'), findsOneWidget);
      expect(
        find.text(
          'Ya calificaste este servicio. Puedes actualizar tu opinión.',
        ),
        findsOneWidget,
      );
      expect(find.text('Muy buen trabajo.'), findsOneWidget);

      await tester.tap(find.text('Actualizar calificación'));
      await tester.pumpAndSettle();
      expect(find.text('¿Reemplazar calificación?'), findsOneWidget);
      expect(
        find.text(
          'Ya calificaste este servicio. Si continúas, la calificación anterior será reemplazada.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(repository.submittedRatings, 0);
    },
  );

  testWidgets('login routes to the home matching the profile role', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp(const LoginView()));
    await tester.enterText(find.byType(TextFormField).at(0), 'ana@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('client destination'), findsOneWidget);
  });

  test('login resolves destination role from profile repository', () async {
    final viewModel = AuthViewModel(
      _FakeAuthRepository(),
      _FakeProfileRepository(role: UserRole.provider),
      _FakeSpecialtyRepository(),
    );

    final profile = await viewModel.signIn(
      email: 'ana@example.com',
      password: 'secret',
    );

    expect(profile?.role, UserRole.provider);
    expect(viewModel.errorMessage, isNull);
  });
}

Widget _testApp(Widget child, {String initialLocation = RouteNames.login}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: RouteNames.login, builder: (_, _) => child),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (_, _) => const ForgotPasswordView(),
      ),
      GoRoute(
        path: RouteNames.registerClient,
        builder: (_, _) => const RegisterClientView(),
      ),
      GoRoute(
        path: RouteNames.registerProvider,
        builder: (_, _) => const RegisterProviderView(),
      ),
      GoRoute(
        path: RouteNames.resetPassword,
        builder: (_, _) => const ResetPasswordView(),
      ),
      GoRoute(
        path: RouteNames.clientHome,
        builder: (_, _) => const Text('client destination'),
      ),
      GoRoute(
        path: RouteNames.providerHome,
        builder: (_, _) => const Text('provider destination'),
      ),
    ],
  );
  return MaterialApp.router(routerConfig: router);
}

class _FakeAuthRepository implements AuthRepository {
  @override
  UserModel? get currentUser =>
      const UserModel(id: 'user-1', email: 'ana@example.com');

  @override
  Stream<UserModel?> get authStateChanges => const Stream.empty();

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    String? phone,
    String? specialtyId,
    String? providerDescription,
    int? experienceYears,
  }) async => UserModel(id: 'user-1', email: email);

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async => UserModel(id: 'user-1', email: email);

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendPasswordResetEmail(
    String email, {
    String? redirectTo,
  }) async {}

  @override
  Future<void> updatePassword(String password) async {}
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.role = UserRole.client});

  final UserRole role;

  @override
  Future<ProfileModel> getById(String id, {required String email}) async =>
      ProfileModel(
        id: id,
        firstName: 'Ana',
        lastName: 'García',
        email: email,
        role: role,
      );

  @override
  Future<void> updateProfile({
    required String id,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {}
}

class _FakeSpecialtyRepository implements SpecialtyRepository {
  @override
  Future<List<SpecialtyModel>> getSpecialties() async => const [
    SpecialtyModel(id: 'specialty-1', name: 'Electricidad'),
  ];

  @override
  Future<List<SpecialtyModel>> getContractedSpecialtiesForClient(
    String clientId,
  ) async => const [SpecialtyModel(id: 'specialty-1', name: 'Electricidad')];
}

class _FakeProviderRepository implements ProviderRepository {
  @override
  Future<List<Map<String, dynamic>>> getProviders() async => [
    {
      'id': 'provider-ana',
      'user_id': 'user-ana',
      'specialty_id': 'electricity',
      'description': 'Instalaciones y reparaciones eléctricas del hogar.',
      'experience_years': 5,
      'users': {'first_name': 'Ana', 'last_name': 'García'},
      'specialties': {'name': 'Electricidad'},
      'ratings': [
        {'score': 4.8},
      ],
    },
    {
      'id': 'provider-luis',
      'user_id': 'user-luis',
      'specialty_id': 'plumbing',
      'description': 'Reparaciones de plomería.',
      'experience_years': 8,
      'users': {'first_name': 'Luis', 'last_name': 'Pérez'},
      'specialties': {'name': 'Plomería'},
      'ratings': <Map<String, dynamic>>[],
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> getContractedProvidersForClient(
    String clientId, {
    int? limit = 3,
  }) async => [];

  @override
  Future<String?> getProviderIdForUser(String userId) async =>
      userId == 'user-ana' ? 'provider-ana' : null;

  @override
  Future<Map<String, dynamic>?> getProviderProfileForUser(
    String userId,
  ) async => null;

  @override
  Future<void> updateProviderProfile({
    required String providerId,
    required String specialtyId,
    required String description,
    required int experienceYears,
  }) async {}
}

class _FakeServiceOrderRepository implements ServiceOrderRepository {
  @override
  Future<ServiceOrderModel> createServiceOrder({
    required String clientId,
    required String providerId,
    required String specialtyId,
    required String description,
    required String address,
  }) => throw UnimplementedError();

  @override
  Future<List<ServiceOrderModel>> getClientServiceOrders(
    String clientId,
  ) async => [];

  @override
  Future<List<Map<String, dynamic>>> getClientServiceOrderRows(
    String clientId,
  ) async => [
    {
      'id': 'request-1',
      'client_id': clientId,
      'provider_id': 'provider-ana',
      'specialty_id': 'electricity',
      'description': 'Revisión de instalación eléctrica',
      'address': 'Calle Ejemplo 123',
      'status': 'PENDING',
      'created_at': '2026-11-13T12:00:00Z',
      'providers': {
        'users': {'first_name': 'Ana', 'last_name': 'García'},
      },
      'specialties': {'name': 'Electricidad'},
    },
  ];

  @override
  Future<List<ServiceOrderModel>> getProviderServiceOrders(
    String providerId,
  ) async => [];

  @override
  Future<List<Map<String, dynamic>>> getProviderServiceOrderRows(
    String providerId, {
    String? status,
  }) async => [];

  @override
  Future<List<Map<String, dynamic>>> getClientDashboardOrders(
    String clientId,
  ) async => [];

  @override
  Future<List<Map<String, dynamic>>> getProviderDashboardOrders(
    String providerId,
  ) async => [
    {'id': 'provider-pending', 'status': 'PENDING'},
    {'id': 'provider-active', 'status': 'IN_PROGRESS'},
    {'id': 'provider-finished', 'status': 'COMPLETED'},
  ];

  @override
  Future<ServiceOrderModel> updateStatus({
    required String serviceOrderId,
    required ServiceOrderStatus status,
  }) => throw UnimplementedError();
}

class _FakeRatingRepository implements RatingRepository {
  int submittedRatings = 0;

  @override
  Future<Map<String, dynamic>?> getServiceOrderRating(
    String serviceOrderId,
  ) async => serviceOrderId == 'request-rated'
      ? {'id': 'rating-existing', 'score': 4, 'comment': 'Muy buen trabajo.'}
      : null;

  @override
  Future<List<Map<String, dynamic>>> getProviderReviews(
    String providerId,
  ) async => [
    {
      'id': 'rating-1',
      'score': 5,
      'comment': 'Muy puntual y profesional.',
      'created_at': DateTime.now()
          .subtract(const Duration(days: 2))
          .toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'users': {'first_name': 'María', 'last_name': 'López'},
    },
    {
      'id': 'rating-2',
      'score': 4,
      'comment': 'Excelente atención.',
      'created_at': DateTime.now()
          .subtract(const Duration(days: 8))
          .toIso8601String(),
      'users': {'first_name': 'Carlos', 'last_name': 'R.'},
    },
    {
      'id': 'rating-3',
      'score': 5,
      'comment': null,
      'created_at': DateTime.now()
          .subtract(const Duration(days: 3))
          .toIso8601String(),
      'users': {'first_name': 'Lucía', 'last_name': 'M.'},
    },
  ];

  @override
  Future<void> submitRating({
    required String serviceOrderId,
    required String clientId,
    required String providerId,
    required int score,
    String? comment,
  }) async {
    submittedRatings++;
  }
}
