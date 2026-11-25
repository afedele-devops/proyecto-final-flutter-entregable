import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/repository/profile_repository.dart';
import 'package:servilink/injection_container.dart';

class AuthenticatedProfileLoader extends StatefulWidget {
  const AuthenticatedProfileLoader({
    required this.initialProfile,
    required this.builder,
    super.key,
  });

  final ProfileModel? initialProfile;
  final Widget Function(ProfileModel?) builder;

  @override
  State<AuthenticatedProfileLoader> createState() =>
      _AuthenticatedProfileLoaderState();
}

class _AuthenticatedProfileLoaderState
    extends State<AuthenticatedProfileLoader> {
  late Future<ProfileModel?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<ProfileModel?> _loadProfile() async {
    final sessionUser = Supabase.instance.client.auth.currentUser;
    if (sessionUser == null) return widget.initialProfile;

    final email = sessionUser.email;
    if (email == null || email.isEmpty) return widget.initialProfile;

    return getIt<ProfileRepository>().getById(sessionUser.id, email: email);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ProfileModel?>(
    future: _profileFuture,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudo cargar tu perfil.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(() {
                      _profileFuture = _loadProfile();
                    }),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return widget.builder(snapshot.data ?? widget.initialProfile);
    },
  );
}
