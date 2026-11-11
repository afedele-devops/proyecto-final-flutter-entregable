/// Authentication identity returned by Supabase Auth.
///
/// Application profile data (name, phone, and role) belongs to ProfileModel.
class UserModel {
  const UserModel({required this.id, required this.email});

  /// UUID shared with the corresponding `public.users` profile.
  final String id;
  final String email;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final email = json['email'] as String?;

    if (id == null || id.isEmpty) {
      throw const FormatException('El usuario de autenticación no tiene id.');
    }
    if (email == null || email.isEmpty) {
      throw const FormatException(
        'El usuario de autenticación no tiene email.',
      );
    }

    return UserModel(id: id, email: email);
  }

  Map<String, dynamic> toJson() => {'id': id, 'email': email};
}
