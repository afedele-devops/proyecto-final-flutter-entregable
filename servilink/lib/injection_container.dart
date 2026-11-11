import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/repository/auth_repository.dart';
import 'package:servilink/core/repository/auth_repository_impl.dart';
import 'package:servilink/core/repository/service_order_repository.dart';
import 'package:servilink/core/repository/service_order_repository_impl.dart';
import 'package:servilink/core/repository/specialty_repository.dart';
import 'package:servilink/core/repository/specialty_repository_impl.dart';

final getIt = GetIt.instance;

void configureDependencies() {
  if (!getIt.isRegistered<SupabaseClient>()) {
    getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  }

  if (!getIt.isRegistered<SpecialtyRepository>()) {
    getIt.registerLazySingleton<SpecialtyRepository>(
      () => SpecialtyRepositoryImpl(getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<ServiceOrderRepository>()) {
    getIt.registerLazySingleton<ServiceOrderRepository>(
      () => ServiceOrderRepositoryImpl(getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<AuthRepository>()) {
    getIt.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(getIt<SupabaseClient>()),
    );
  }
}
