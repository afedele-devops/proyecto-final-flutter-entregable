import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Repositories
import 'package:servilink/core/repository/auth_repository.dart';
import 'package:servilink/core/repository/auth_repository_impl.dart';
import 'package:servilink/core/repository/profile_repository.dart';
import 'package:servilink/core/repository/profile_repository_impl.dart';
import 'package:servilink/core/repository/rating_repository.dart';
import 'package:servilink/core/repository/rating_repository_impl.dart';
import 'package:servilink/core/repository/provider_repository.dart';
import 'package:servilink/core/repository/provider_repository_impl.dart';
import 'package:servilink/core/repository/service_order_repository.dart';
import 'package:servilink/core/repository/service_order_repository_impl.dart';
import 'package:servilink/core/repository/specialty_repository.dart';
import 'package:servilink/core/repository/specialty_repository_impl.dart';
// Auth ViewModels
import 'package:servilink/viewmodel/auth/auth_view_model.dart';
// Client ViewModels
import 'package:servilink/viewmodel/client/client_home_view_model.dart';
import 'package:servilink/viewmodel/client/client_profile_view_model.dart';
import 'package:servilink/viewmodel/client/provider_search_view_model.dart';
import 'package:servilink/viewmodel/client/rating_view_model.dart';
import 'package:servilink/viewmodel/client/provider_reviews_view_model.dart';
import 'package:servilink/viewmodel/client/client_service_orders_view_model.dart';
// Provider ViewModels
import 'package:servilink/viewmodel/provider/provider_service_orders_view_model.dart';
import 'package:servilink/viewmodel/provider/provider_home_view_model.dart';
import 'package:servilink/viewmodel/provider/provider_profile_view_model.dart';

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

  if (!getIt.isRegistered<RatingRepository>()) {
    getIt.registerLazySingleton<RatingRepository>(
      () => RatingRepositoryImpl(getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<ProviderRepository>()) {
    getIt.registerLazySingleton<ProviderRepository>(
      () => ProviderRepositoryImpl(getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<AuthRepository>()) {
    getIt.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<ProfileRepository>()) {
    getIt.registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(getIt<SupabaseClient>()),
    );
  }

  if (!getIt.isRegistered<AuthViewModel>()) {
    getIt.registerFactory<AuthViewModel>(
      () => AuthViewModel(
        getIt<AuthRepository>(),
        getIt<ProfileRepository>(),
        getIt<SpecialtyRepository>(),
      ),
    );
  }

  if (!getIt.isRegistered<ClientHomeViewModel>()) {
    getIt.registerFactory<ClientHomeViewModel>(
      () => ClientHomeViewModel(
        getIt<SpecialtyRepository>(),
        getIt<ProviderRepository>(),
        getIt<ServiceOrderRepository>(),
      ),
    );
  }

  if (!getIt.isRegistered<ProviderSearchViewModel>()) {
    getIt.registerFactory<ProviderSearchViewModel>(
      () => ProviderSearchViewModel(getIt<ProviderRepository>()),
    );
  }

  if (!getIt.isRegistered<ClientServiceOrdersViewModel>()) {
    getIt.registerFactory<ClientServiceOrdersViewModel>(
      () => ClientServiceOrdersViewModel(getIt<ServiceOrderRepository>()),
    );
  }

  if (!getIt.isRegistered<RatingViewModel>()) {
    getIt.registerFactory<RatingViewModel>(
      () => RatingViewModel(getIt<RatingRepository>()),
    );
  }

  if (!getIt.isRegistered<ProviderReviewsViewModel>()) {
    getIt.registerFactory<ProviderReviewsViewModel>(
      () => ProviderReviewsViewModel(getIt<RatingRepository>()),
    );
  }

  if (!getIt.isRegistered<ClientProfileViewModel>()) {
    getIt.registerFactory<ClientProfileViewModel>(
      () => ClientProfileViewModel(
        getIt<ProfileRepository>(),
        getIt<AuthRepository>(),
      ),
    );
  }

  if (!getIt.isRegistered<ProviderServiceOrdersViewModel>()) {
    getIt.registerFactory<ProviderServiceOrdersViewModel>(
      () => ProviderServiceOrdersViewModel(
        getIt<ProviderRepository>(),
        getIt<ServiceOrderRepository>(),
      ),
    );
  }

  if (!getIt.isRegistered<ProviderHomeViewModel>()) {
    getIt.registerFactory<ProviderHomeViewModel>(
      () => ProviderHomeViewModel(
        getIt<ProviderRepository>(),
        getIt<ServiceOrderRepository>(),
      ),
    );
  }

  if (!getIt.isRegistered<ProviderProfileViewModel>()) {
    getIt.registerFactory<ProviderProfileViewModel>(
      () => ProviderProfileViewModel(
        getIt<ProfileRepository>(),
        getIt<ProviderRepository>(),
        getIt<SpecialtyRepository>(),
        getIt<AuthRepository>(),
      ),
    );
  }
}
