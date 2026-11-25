import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/auth/auth_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthViewModel _viewModel;
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    _viewModel = getIt<AuthViewModel>();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = await _viewModel.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted || profile == null) return;
    context.go(
      profile.role == UserRole.client
          ? RouteNames.clientHome
          : RouteNames.providerHome,
      extra: profile,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: Observer(
        builder: (context) => Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/images/servilink-mark.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                    semanticLabel: 'Marca de ServiLink',
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'ServiLink',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                'Conecta con profesionales de confianza.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              Text(
                'Bienvenido de nuevo',
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: AppColors.textEmphasis),
              ),
              const SizedBox(height: 3),
              Text(
                'Inicia sesión para gestionar tus servicios.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              AuthField(
                label: 'Correo electrónico',
                hint: 'Introduce tu email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (value) => _emailError(value),
              ),
              const SizedBox(height: 17),
              AuthField(
                label: 'Contraseña',
                hint: 'Ingresa tu contraseña',
                controller: _passwordController,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword ? Icons.visibility_off : Icons.visibility,
                    size: 19,
                    color: AppColors.textSecondary,
                  ),
                ),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Ingresa tu contraseña.'
                    : null,
              ),
              AuthTextLink(
                label: '¿Olvidaste tu contraseña?',
                alignment: Alignment.centerLeft,
                onPressed: () => context.push(RouteNames.forgotPassword),
              ),
              const SizedBox(height: 12),
              AuthFeedback(error: _viewModel.errorMessage),
              if (_viewModel.errorMessage != null) const SizedBox(height: 12),
              AuthPrimaryButton(
                label: 'Iniciar sesión',
                isLoading: _viewModel.isLoading,
                onPressed: _signIn,
              ),
              const SizedBox(height: 24),
              const Divider(color: AppColors.divider),
              const SizedBox(height: 18),
              Text(
                '¿Primera vez en ServiLink?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 15),
              OutlinedButton(
                onPressed: () => context.push(RouteNames.registerClient),
                style: _registerButtonStyle,
                child: const Text('Registrarme como cliente'),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => context.push(RouteNames.registerProvider),
                style: _registerButtonStyle,
                child: const Text('Registrarme como proveedor'),
              ),
              const SizedBox(height: 18),
              const Text('Tu próximo servicio empieza aquí.'),
            ],
          ),
        ),
      ),
    );
  }

  ButtonStyle get _registerButtonStyle => OutlinedButton.styleFrom(
    foregroundColor: AppColors.primary,
    minimumSize: const Size(double.infinity, 49),
    side: const BorderSide(color: AppColors.primary),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  String? _emailError(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingresa tu correo.';
    if (!value.contains('@')) return 'Ingresa un correo válido.';
    return null;
  }
}
