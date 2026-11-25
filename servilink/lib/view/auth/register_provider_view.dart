import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/auth/auth_view_model.dart';

class RegisterProviderView extends StatefulWidget {
  const RegisterProviderView({super.key});

  @override
  State<RegisterProviderView> createState() => _RegisterProviderViewState();
}

class _RegisterProviderViewState extends State<RegisterProviderView> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _description = TextEditingController();
  final _experience = TextEditingController();
  final _password = TextEditingController();
  late final AuthViewModel _viewModel;
  late final Future<List<SpecialtyModel>> _specialtiesFuture;
  String? _specialtyId;
  bool _hidePassword = true;

  @override
  void initState() {
    super.initState();
    _viewModel = getIt<AuthViewModel>();
    _specialtiesFuture = _viewModel.loadSpecialties();
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _description.dispose();
    _experience.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = await _viewModel.registerProvider(
      email: _email.text,
      password: _password.text,
      firstName: _firstName.text,
      lastName: _lastName.text,
      phone: _phone.text,
      specialtyId: _specialtyId!,
      description: _description.text,
      experienceYears: int.parse(_experience.text),
    );
    if (!mounted) return;
    if (profile != null) context.go(RouteNames.providerHome, extra: profile);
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
              const AuthHeading('Únete como profesional'),
              const SizedBox(height: 16),
              AuthField(
                label: 'Nombre',
                hint: '',
                controller: _firstName,
                validator: (value) => validateRequired(value, 'tu nombre'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Apellidos',
                hint: '',
                controller: _lastName,
                validator: (value) => validateRequired(value, 'tus apellidos'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Correo electrónico',
                hint: '',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Teléfono (opcional)',
                hint: '',
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: validatePhone,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<SpecialtyModel>>(
                future: _specialtiesFuture,
                builder: (context, snapshot) {
                  final specialties = snapshot.data ?? const [];
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LinearProgressIndicator();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Especialidad',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 7),
                      DropdownButtonFormField<String>(
                        initialValue: _specialtyId,
                        hint: const Text('Seleccionar'),
                        isExpanded: true,
                        decoration: const InputDecoration(
                          filled: true,
                          fillColor: AppColors.surface,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(),
                        ),
                        items: specialties
                            .map(
                              (specialty) => DropdownMenuItem(
                                value: specialty.id,
                                child: Text(specialty.name),
                              ),
                            )
                            .toList(),
                        onChanged: snapshot.hasError || specialties.isEmpty
                            ? null
                            : (value) => setState(() => _specialtyId = value),
                        validator: (value) => value == null
                            ? 'Selecciona una especialidad.'
                            : null,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Descripción profesional',
                hint: '',
                controller: _description,
                maxLines: 2,
                validator: (value) =>
                    validateRequired(value, 'una descripción profesional'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Años de experiencia',
                hint: '',
                controller: _experience,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || int.tryParse(value) == null) {
                    return 'Ingresa un número de años válido.';
                  }
                  if (int.parse(value) < 0) return 'No puede ser negativo.';
                  return null;
                },
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 10),
              AuthField(
                label: 'Contraseña',
                hint: '',
                controller: _password,
                obscureText: _hidePassword,
                validator: validatePassword,
                textInputAction: TextInputAction.done,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword ? Icons.visibility_off : Icons.visibility,
                    size: 19,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              AuthFeedback(
                error: _viewModel.errorMessage,
                message: _viewModel.infoMessage,
              ),
              if (_viewModel.errorMessage != null ||
                  _viewModel.infoMessage != null)
                const SizedBox(height: 10),
              AuthPrimaryButton(
                label: 'Registrarme',
                isLoading: _viewModel.isLoading,
                onPressed: _submit,
              ),
              AuthTextLink(
                label: 'Volver al acceso',
                onPressed: () => context.go(RouteNames.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
