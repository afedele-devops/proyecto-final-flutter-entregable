import 'package:mobx/mobx.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/repository/auth_repository.dart';
import 'package:servilink/core/repository/profile_repository.dart';
import 'package:servilink/core/repository/provider_repository.dart';
import 'package:servilink/core/repository/specialty_repository.dart';

part 'provider_profile_view_model.g.dart';

class ProviderProfileViewModel = _ProviderProfileViewModel
    with _$ProviderProfileViewModel;

abstract class _ProviderProfileViewModel with Store {
  _ProviderProfileViewModel(
    this._profileRepository,
    this._providerRepository,
    this._specialtyRepository,
    this._authRepository,
  );

  final ProfileRepository _profileRepository;
  final ProviderRepository _providerRepository;
  final SpecialtyRepository _specialtyRepository;
  final AuthRepository _authRepository;

  @observable
  ObservableList<SpecialtyModel> specialties = ObservableList.of([]);

  @observable
  String firstName = '';

  @observable
  String lastName = '';

  @observable
  String phone = '';

  @observable
  String description = '';

  @observable
  String experienceYears = '0';

  @observable
  String? providerId;

  @observable
  String? specialtyId;

  @observable
  double rating = 0;

  @observable
  int ratingCount = 0;

  @observable
  bool isLoading = false;

  @observable
  bool isSaving = false;

  @observable
  bool isSigningOut = false;

  @observable
  String? errorMessage;

  @observable
  String? infoMessage;

  @action
  Future<void> loadProfile(ProfileModel? profile) async {
    isLoading = true;
    errorMessage = null;
    if (profile != null) {
      firstName = profile.firstName;
      lastName = profile.lastName;
      phone = profile.phone ?? '';
    }
    try {
      final loadedSpecialties = await _specialtyRepository.getSpecialties();
      specialties
        ..clear()
        ..addAll(loadedSpecialties);
      final userId = profile?.id;
      final row = userId == null
          ? null
          : await _providerRepository.getProviderProfileForUser(userId);
      if (row != null) {
        providerId = row['id'] as String?;
        specialtyId = row['specialty_id'] as String?;
        description = row['description'] as String? ?? '';
        experienceYears = '${row['experience_years'] ?? 0}';
        _loadRatings(row['ratings']);
      }
    } catch (_) {
      errorMessage = 'No se pudo cargar el perfil profesional.';
    } finally {
      isLoading = false;
    }
  }

  void _loadRatings(Object? value) {
    final rows = value is List ? value : const [];
    final scores = rows
        .whereType<Map>()
        .map((row) => (row['score'] as num?)?.toDouble())
        .whereType<double>()
        .toList(growable: false);
    ratingCount = scores.length;
    rating = scores.isEmpty
        ? 0
        : scores.reduce((a, b) => a + b) / scores.length;
  }

  @action
  void updateFirstName(String value) => firstName = value;

  @action
  void updateLastName(String value) => lastName = value;

  @action
  void updatePhone(String value) => phone = value;

  @action
  void updateDescription(String value) => description = value;

  @action
  void updateExperienceYears(String value) => experienceYears = value;

  @action
  void selectSpecialty(String? value) => specialtyId = value;

  @action
  Future<bool> save(String? userId) async {
    final currentProviderId = providerId;
    final currentSpecialtyId = specialtyId;
    final years = int.tryParse(experienceYears);
    if (userId == null ||
        currentProviderId == null ||
        currentSpecialtyId == null ||
        years == null) {
      errorMessage = 'No se pudo identificar el perfil profesional.';
      return false;
    }
    isSaving = true;
    errorMessage = null;
    infoMessage = null;
    try {
      await _profileRepository.updateProfile(
        id: userId,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );
      await _providerRepository.updateProviderProfile(
        providerId: currentProviderId,
        specialtyId: currentSpecialtyId,
        description: description,
        experienceYears: years,
      );
      infoMessage = 'Perfil actualizado.';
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
