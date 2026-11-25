import 'package:servilink/core/model/profile_model.dart';

abstract interface class ProfileRepository {
  Future<ProfileModel> getById(String id, {required String email});

  Future<void> updateProfile({
    required String id,
    required String firstName,
    required String lastName,
    String? phone,
  });
}
