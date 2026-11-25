import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_breakpoints.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:servilink/injection_container.dart';
import 'package:servilink/view/shared/navigation/provider_bottom_navigation_bar.dart';
import 'package:servilink/view/shared/header/authenticated_header.dart';
import 'package:servilink/view/shared/auth_ui.dart';
import 'package:servilink/viewmodel/provider/provider_profile_view_model.dart';

class ProviderProfileView extends StatefulWidget {
  const ProviderProfileView({super.key, this.profile});
  final ProfileModel? profile;
  @override
  State<ProviderProfileView> createState() => _ProviderProfileViewState();
}

class _ProviderProfileViewState extends State<ProviderProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  final _description = TextEditingController();
  final _experience = TextEditingController();
  late final ProviderProfileViewModel _viewModel =
      getIt<ProviderProfileViewModel>();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    await _viewModel.loadProfile(widget.profile);
    if (!mounted) return;
    _firstName.text = _viewModel.firstName;
    _lastName.text = _viewModel.lastName;
    _phone.text = _viewModel.phone;
    _description.text = _viewModel.description;
    _experience.text = _viewModel.experienceYears;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _description.dispose();
    _experience.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = widget.profile;
    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo identificar el perfil profesional.'),
        ),
      );
      return;
    }
    _viewModel
      ..updateFirstName(_firstName.text)
      ..updateLastName(_lastName.text)
      ..updatePhone(_phone.text)
      ..updateDescription(_description.text)
      ..updateExperienceYears(_experience.text);
    final success = await _viewModel.save(profile.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? (_viewModel.infoMessage ?? 'Perfil actualizado.')
              : (_viewModel.errorMessage ??
                    'No se pudieron guardar los cambios.'),
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    final success = await _viewModel.signOut();
    if (!mounted) return;
    if (success) {
      context.go(RouteNames.login);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _viewModel.errorMessage ?? 'No se pudo cerrar la sesión.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Column(
        children: [
          AuthenticatedHeader(profile: widget.profile, fallbackInitials: 'AG'),
          Expanded(
            child: Observer(
              builder: (_) => _viewModel.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Form(
                      key: _formKey,
                      child: ResponsiveBuilder(
                        breakpoints: AppBreakpoints.screen,
                        xs: (context) =>
                            _buildProfileContent(context, wide: false),
                        sm: (context) =>
                            _buildProfileContent(context, wide: true),
                        md: (context) =>
                            _buildProfileContent(context, wide: true),
                        lg: (context) =>
                            _buildProfileContent(context, wide: true),
                        xl: (context) =>
                            _buildProfileContent(context, wide: true),
                        xxl: (context) =>
                            _buildProfileContent(context, wide: true),
                      ),
                    ),
            ),
          ),
          ProviderBottomNavigationBar(
            profile: widget.profile,
            selected: RouteNames.providerProfile,
          ),
        ],
      ),
    ),
  );

  Widget _buildProfileContent(BuildContext context, {required bool wide}) {
    final firstNameField = _field('Nombre', _firstName, validator: _required);
    final lastNameField = _field('Apellidos', _lastName, validator: _required);
    final phoneField = _field(
      'Teléfono',
      _phone,
      keyboardType: TextInputType.phone,
      validator: validatePhone,
    );
    final specialtyField = _specialtyField();
    final descriptionField = _field(
      'Descripción',
      _description,
      validator: _required,
      maxLines: 2,
    );
    final experienceField = _field(
      'Años de experiencia',
      _experience,
      keyboardType: TextInputType.number,
      validator: (value) {
        final years = int.tryParse(value ?? '');
        return years == null || years < 0
            ? 'Ingresa un número de años válido.'
            : null;
      },
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            const Text(
              'Mi perfil profesional',
              style: TextStyle(
                fontSize: AppTypography.pageTitle,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _viewModel.ratingCount == 0
                  ? 'Aún no tienes opiniones'
                  : '★ ${_viewModel.rating.toStringAsFixed(1)} · ${_viewModel.ratingCount} opiniones',
              style: const TextStyle(
                fontSize: AppTypography.label,
                color: AppColors.secondary,
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _viewModel.providerId == null
                    ? null
                    : () => context.push(
                        RouteNames.providerRatings,
                        extra: {
                          'provider': {
                            'id': _viewModel.providerId,
                            'users': {
                              'first_name': _viewModel.firstName,
                              'last_name': _viewModel.lastName,
                            },
                            'specialties': {'name': _specialtyName},
                            'experience_years':
                                int.tryParse(_viewModel.experienceYears) ?? 0,
                          },
                          'profile': widget.profile,
                        },
                      ),
                icon: const Icon(Icons.star_outline, size: 18),
                label: const Text('Ver reseñas'),
              ),
            ),
            const SizedBox(height: 14),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: firstNameField),
                  const SizedBox(width: 16),
                  Expanded(child: lastNameField),
                ],
              )
            else ...[
              firstNameField,
              lastNameField,
            ],
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: phoneField),
                  const SizedBox(width: 16),
                  Expanded(child: specialtyField),
                ],
              )
            else ...[
              phoneField,
              specialtyField,
            ],
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: descriptionField),
                  const SizedBox(width: 16),
                  Expanded(child: experienceField),
                ],
              )
            else ...[
              descriptionField,
              experienceField,
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: wide ? 360 : double.infinity,
                child: Observer(
                  builder: (_) => SizedBox(
                    height: 46,
                    child: FilledButton(
                      onPressed: _viewModel.isSaving ? null : _save,
                      child: _viewModel.isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Guardar cambios'),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: wide ? 32 : 24),
            const Divider(color: AppColors.border),
            const SizedBox(height: 14),
            Align(
              alignment: wide ? Alignment.centerLeft : Alignment.center,
              child: SizedBox(
                width: wide ? 280 : double.infinity,
                child: Observer(
                  builder: (_) => OutlinedButton(
                    onPressed: _viewModel.isSigningOut ? null : _signOut,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: AppColors.brandBlue,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _viewModel.isSigningOut
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Cerrar sesión'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specialtyField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Especialidad', style: _labelStyle),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        initialValue:
            _viewModel.specialties.any(
              (specialty) => specialty.id == _viewModel.specialtyId,
            )
            ? _viewModel.specialtyId
            : null,
        style: const TextStyle(
          fontSize: AppTypography.body,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.brandBlue,
              width: 1.5,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        items: _viewModel.specialties
            .map(
              (specialty) => DropdownMenuItem(
                value: specialty.id,
                child: Text(specialty.name),
              ),
            )
            .toList(),
        onChanged: _viewModel.selectSpecialty,
        validator: (value) =>
            value == null ? 'Selecciona una especialidad.' : null,
      ),
      const SizedBox(height: 9),
    ],
  );

  String get _specialtyName {
    for (final specialty in _viewModel.specialties) {
      if (specialty.id == _viewModel.specialtyId) return specialty.name;
    }
    return 'Servicio';
  }
}

Widget _field(
  String label,
  TextEditingController? controller, {
  String? initial,
  bool readOnly = false,
  TextInputType? keyboardType,
  String? Function(String?)? validator,
  int maxLines = 1,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 9),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: AppTypography.label,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        initialValue: controller == null ? initial : null,
        readOnly: readOnly,
        keyboardType: keyboardType,
        validator: validator,
        maxLines: maxLines,
        style: const TextStyle(
          fontSize: AppTypography.body,
          color: AppColors.textPrimary,
        ),
        cursorColor: AppColors.brandBlue,
        decoration: InputDecoration(
          hintText: '',
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: AppColors.brandBlue, width: 1.5),
          ),
        ),
      ),
    ],
  ),
);

const _labelStyle = TextStyle(
  fontSize: AppTypography.label,
  fontWeight: FontWeight.w600,
  color: AppColors.textSecondary,
);

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'Este campo es obligatorio.' : null;
