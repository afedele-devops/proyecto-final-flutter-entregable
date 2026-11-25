import 'package:mobx/mobx.dart';
import 'package:flutter/foundation.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/model/user_model.dart';
import 'package:servilink/core/repository/auth_repository.dart';
import 'package:servilink/core/repository/profile_repository.dart';
import 'package:servilink/core/repository/specialty_repository.dart';

part 'auth_view_model.g.dart';

class AuthViewModel = _AuthViewModel with _$AuthViewModel;

abstract class _AuthViewModel with Store {
  _AuthViewModel(
    this._authRepository,
    this._profileRepository,
    this._specialtyRepository,
  );

  final AuthRepository _authRepository;
  final ProfileRepository _profileRepository;
  final SpecialtyRepository _specialtyRepository;

  @observable
  bool isLoading = false;

  @observable
  String? errorMessage;

  @observable
  String? infoMessage;

  @action
  Future<ProfileModel?> signIn({
    required String email,
    required String password,
  }) async {
    _begin();
    try {
      final user = await _authRepository.signIn(
        email: email,
        password: password,
      );
      return await _profileFor(user);
    } catch (error) {
      errorMessage = _readableError(error);
      return null;
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<ProfileModel?> registerClient({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    return _register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      role: UserRole.client,
      phone: phone,
    );
  }

  @action
  Future<ProfileModel?> registerProvider({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String specialtyId,
    required String description,
    required int experienceYears,
    String? phone,
  }) async {
    return _register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      role: UserRole.provider,
      phone: phone,
      specialtyId: specialtyId,
      providerDescription: description,
      experienceYears: experienceYears,
    );
  }

  @action
  Future<void> sendPasswordResetEmail(String email) async {
    _begin();
    try {
      await _authRepository.sendPasswordResetEmail(
        email,
        redirectTo: kIsWeb
            ? '${Uri.base.origin}/?flow=recovery'
            : defaultTargetPlatform == TargetPlatform.android
            ? 'servilink://reset-password'
            : null,
      );
      infoMessage =
          'Si el correo está registrado, recibirás instrucciones para '
          'recuperar tu acceso.';
    } catch (error) {
      errorMessage = _readableError(error);
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<bool> updatePassword(String password) async {
    _begin();
    try {
      await _authRepository.updatePassword(password);
      infoMessage = 'Tu contraseña se actualizó. Inicia sesión con la nueva.';
      try {
        await _authRepository.signOut();
      } catch (_) {
        // The password is already updated; a sign-out failure must not mask it.
      }
      return true;
    } catch (error) {
      errorMessage = _readableError(error);
      return false;
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<List<SpecialtyModel>> loadSpecialties() async {
    _begin();
    try {
      return await _specialtyRepository.getSpecialties();
    } catch (error) {
      errorMessage = _readableError(error);
      return const [];
    } finally {
      isLoading = false;
    }
  }

  Future<ProfileModel?> _register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    String? phone,
    String? specialtyId,
    String? providerDescription,
    int? experienceYears,
  }) async {
    _begin();
    try {
      final user = await _authRepository.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        role: role,
        phone: phone,
        specialtyId: specialtyId,
        providerDescription: providerDescription,
        experienceYears: experienceYears,
      );
      if (_authRepository.currentUser == null) {
        infoMessage =
            'Cuenta creada. Revisa tu correo para confirmar el registro '
            'y luego inicia sesión.';
        return null;
      }
      return await _profileFor(user);
    } catch (error) {
      errorMessage = _readableError(error);
      return null;
    } finally {
      isLoading = false;
    }
  }

  Future<ProfileModel> _profileFor(UserModel user) {
    return _profileRepository.getById(user.id, email: user.email);
  }

  void _begin() {
    isLoading = true;
    errorMessage = null;
    infoMessage = null;
  }

  String _readableError(Object error) {
    final message = error.toString();
    if (message.contains('Invalid login credentials')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (message.contains('User already registered')) {
      return 'Ya existe una cuenta con este correo.';
    }
    if (message.contains('Password should be')) {
      return 'La contraseña no cumple los requisitos de seguridad.';
    }
    return 'No se pudo completar la operación. Verifica tus datos e inténtalo de nuevo.';
  }
}
