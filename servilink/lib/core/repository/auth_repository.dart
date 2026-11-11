import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/model/user_model.dart';

abstract interface class AuthRepository {
  Future<UserModel> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    String? phone,
  });

  Future<UserModel> signIn({required String email, required String password});

  Future<void> signOut();

  UserModel? get currentUser;

  Stream<UserModel?> get authStateChanges;
}
