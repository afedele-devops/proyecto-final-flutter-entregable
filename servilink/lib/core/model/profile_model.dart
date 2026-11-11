import 'package:servilink/core/constants/app_enums.dart';

class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.phone,
    this.createdAt,
  });

  /// UUID shared with the corresponding Supabase Auth user.
  final String id;
  final String firstName;
  final String lastName;

  /// Email comes from Supabase Auth (`auth.users`), not `public.users`.
  final String email;
  final String? phone;
  final UserRole role;
  final DateTime? createdAt;

  factory ProfileModel.fromJson(
    Map<String, dynamic> json, {
    required String email,
  }) {
    final roleValue = json['role'] as String?;
    final role = UserRole.values.firstWhere(
      (value) => value.databaseValue == roleValue,
      orElse: () =>
          throw FormatException('Rol de perfil desconocido: $roleValue'),
    );

    final createdAtValue = json['created_at'] as String?;

    return ProfileModel(
      id: json['id'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: email,
      phone: json['phone'] as String?,
      role: role,
      createdAt: createdAtValue == null ? null : DateTime.parse(createdAtValue),
    );
  }

  /// Serializes profile fields for `public.users`; email is owned by Supabase
  /// Auth, and Supabase fills `created_at` when it is not supplied.
  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'phone': phone,
    'role': role.databaseValue,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
  };
}
