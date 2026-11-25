import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/repository/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<ProfileModel> getById(String id, {required String email}) async {
    final row = await _client.from('users').select().eq('id', id).single();
    return ProfileModel.fromJson(row, email: email);
  }

  @override
  Future<void> updateProfile({
    required String id,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    await _client
        .from('users')
        .update({
          'first_name': firstName.trim(),
          'last_name': lastName.trim(),
          'phone': phone?.trim().isEmpty ?? true ? null : phone!.trim(),
        })
        .eq('id', id);
  }
}
