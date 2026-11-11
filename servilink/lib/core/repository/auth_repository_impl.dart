import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/model/user_model.dart';
import 'package:servilink/core/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    String? phone,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        'first_name': firstName.trim(),
        'last_name': lastName.trim(),
        'phone': phone?.trim(),
        'role': role.databaseValue,
      },
    );

    final user = response.user;
    if (user == null) {
      throw StateError('Supabase Auth no devolvió el usuario registrado.');
    }

    return UserModel.fromJson(user.toJson());
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw StateError('Supabase Auth no devolvió el usuario autenticado.');
    }

    return UserModel.fromJson(user.toJson());
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  UserModel? get currentUser {
    final user = _client.auth.currentUser;
    return user == null ? null : UserModel.fromJson(user.toJson());
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _client.auth.onAuthStateChange.map((authState) {
      final user = authState.session?.user;
      return user == null ? null : UserModel.fromJson(user.toJson());
    });
  }
}
