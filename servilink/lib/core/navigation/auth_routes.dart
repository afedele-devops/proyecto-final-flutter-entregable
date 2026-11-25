import 'package:go_router/go_router.dart';
import 'package:servilink/view/auth/splash_view.dart';
import 'package:servilink/view/auth/login_view.dart';
import 'package:servilink/view/auth/forgot_password_view.dart';
import 'package:servilink/view/auth/reset_password_view.dart';
import 'package:servilink/view/auth/register_client_view.dart';
import 'package:servilink/view/auth/register_provider_view.dart';
import 'package:servilink/core/navigation/route_names.dart';

abstract final class AuthRoutes {
  static List<RouteBase> get routes => [
    GoRoute(
      path: RouteNames.splash,
      builder: (context, state) => const SplashView(),
    ),
    GoRoute(
      path: RouteNames.login,
      builder: (context, state) => const LoginView(),
    ),
    GoRoute(
      path: RouteNames.forgotPassword,
      builder: (context, state) => const ForgotPasswordView(),
    ),
    GoRoute(
      path: RouteNames.resetPassword,
      builder: (context, state) => const ResetPasswordView(),
    ),
    GoRoute(
      path: RouteNames.registerClient,
      builder: (context, state) => const RegisterClientView(),
    ),
    GoRoute(
      path: RouteNames.registerProvider,
      builder: (context, state) => const RegisterProviderView(),
    ),
  ];
}
