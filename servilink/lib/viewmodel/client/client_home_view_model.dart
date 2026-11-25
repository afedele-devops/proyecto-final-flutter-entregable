import 'package:mobx/mobx.dart';

import 'package:servilink/core/model/specialty_model.dart';
import 'package:servilink/core/repository/provider_repository.dart';
import 'package:servilink/core/repository/service_order_repository.dart';
import 'package:servilink/core/repository/specialty_repository.dart';

part 'client_home_view_model.g.dart';

class ClientHomeViewModel = _ClientHomeViewModel with _$ClientHomeViewModel;

abstract class _ClientHomeViewModel with Store {
  _ClientHomeViewModel(
    this._specialtyRepository,
    this._providerRepository,
    this._serviceOrderRepository,
  );

  final SpecialtyRepository _specialtyRepository;
  final ProviderRepository _providerRepository;
  final ServiceOrderRepository _serviceOrderRepository;

  @observable
  ObservableList<SpecialtyModel> specialties = ObservableList.of([]);

  @observable
  ObservableList<Map<String, dynamic>> featuredProviders = ObservableList.of(
    [],
  );

  @observable
  ObservableList<Map<String, dynamic>> recentOrders = ObservableList.of([]);

  @observable
  bool loadingSpecialties = false;

  @observable
  bool loadingProviders = false;

  @observable
  bool loadingOrders = false;

  @observable
  String? specialtiesError;

  @observable
  String? providersError;

  @observable
  String? ordersError;

  @action
  Future<void> loadSpecialties(String? clientId) async {
    loadingSpecialties = true;
    specialtiesError = null;
    try {
      specialties
        ..clear()
        ..addAll(
          clientId == null || clientId.isEmpty
              ? const <SpecialtyModel>[]
              : await _specialtyRepository.getContractedSpecialtiesForClient(
                  clientId,
                ),
        );
    } catch (_) {
      specialtiesError = 'No se pudieron cargar las especialidades.';
    } finally {
      loadingSpecialties = false;
    }
  }

  @action
  Future<void> loadFeaturedProviders(String? clientId) async {
    loadingProviders = true;
    providersError = null;
    try {
      featuredProviders
        ..clear()
        ..addAll(
          clientId == null || clientId.isEmpty
              ? const <Map<String, dynamic>>[]
              : await _providerRepository.getContractedProvidersForClient(
                  clientId,
                  limit: null,
                ),
        );
    } catch (_) {
      providersError = 'No se pudieron cargar los profesionales.';
    } finally {
      loadingProviders = false;
    }
  }

  @action
  Future<void> loadRecentOrders(String? clientId) async {
    loadingOrders = true;
    ordersError = null;
    try {
      recentOrders
        ..clear()
        ..addAll(
          clientId == null || clientId.isEmpty
              ? const <Map<String, dynamic>>[]
              : await _serviceOrderRepository.getClientDashboardOrders(
                  clientId,
                ),
        );
    } catch (_) {
      ordersError = 'No se pudieron cargar tus solicitudes.';
    } finally {
      loadingOrders = false;
    }
  }

  @action
  Future<void> retrySpecialties(String? clientId) => loadSpecialties(clientId);

  @action
  Future<void> retryProviders(String? clientId) =>
      loadFeaturedProviders(clientId);

  @action
  Future<void> retryOrders(String? clientId) => loadRecentOrders(clientId);
}
