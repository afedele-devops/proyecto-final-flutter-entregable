import 'package:mobx/mobx.dart';

import 'package:servilink/core/repository/auth_repository.dart';
import 'package:servilink/core/repository/profile_repository.dart';

part 'client_profile_view_model.g.dart';

class ClientProfileViewModel = _ClientProfileViewModel
    with _$ClientProfileViewModel;

abstract class _ClientProfileViewModel with Store {
  _ClientProfileViewModel(this._profileRepository, this._authRepository);

  final ProfileRepository _profileRepository;
  final AuthRepository _authRepository;

  @observable
  bool isSaving = false;

  @observable
  bool isSigningOut = false;

  @observable
  String? errorMessage;

  @action
  Future<bool> save({
    required String id,
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    isSaving = true;
    errorMessage = null;
    try {
      await _profileRepository.updateProfile(
        id: id,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
      return true;
    } catch (_) {
      errorMessage = 'No se pudieron guardar los cambios.';
      return false;
    } finally {
      isSaving = false;
    }
  }

  @action
  Future<bool> signOut() async {
    isSigningOut = true;
    errorMessage = null;
    try {
      await _authRepository.signOut();
      return true;
    } catch (_) {
      errorMessage = 'No se pudo cerrar la sesión.';
      return false;
    } finally {
      isSigningOut = false;
    }
  }
}
