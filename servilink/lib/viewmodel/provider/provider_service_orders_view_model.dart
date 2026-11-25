import 'package:mobx/mobx.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/repository/provider_repository.dart';
import 'package:servilink/core/repository/service_order_repository.dart';

part 'provider_service_orders_view_model.g.dart';

class ProviderServiceOrdersViewModel = _ProviderServiceOrdersViewModel
    with _$ProviderServiceOrdersViewModel;

abstract class _ProviderServiceOrdersViewModel with Store {
  _ProviderServiceOrdersViewModel(
    this._providerRepository,
    this._serviceOrderRepository,
  );

  final ProviderRepository _providerRepository;
  final ServiceOrderRepository _serviceOrderRepository;

  @observable
  ObservableList<Map<String, dynamic>> orders = ObservableList.of([]);

  @observable
  bool isLoading = false;

  @observable
  bool isSubmitting = false;

  @observable
  String? errorMessage;

  @observable
  String statusFilter = 'PENDING';

  @observable
  String currentStatus = 'PENDING';

  @action
  Future<void> loadDashboard(String? userId) async {
    isLoading = true;
    errorMessage = null;
    try {
      final providerId = userId == null || userId.isEmpty
          ? null
          : await _providerRepository.getProviderIdForUser(userId);
      orders
        ..clear()
        ..addAll(
          providerId == null
              ? const <Map<String, dynamic>>[]
              : await _serviceOrderRepository.getProviderDashboardOrders(
                  providerId,
                ),
        );
    } catch (_) {
      errorMessage = 'No se pudieron cargar tus solicitudes.';
    } finally {
      isLoading = false;
    }
  }

  @action
  Future<void> loadProviderOrders(String? userId, {String? status}) async {
    if (status != null) statusFilter = status;
    isLoading = true;
    errorMessage = null;
    try {
      final providerId = userId == null || userId.isEmpty
          ? null
          : await _providerRepository.getProviderIdForUser(userId);
      orders
        ..clear()
        ..addAll(
          providerId == null
              ? const <Map<String, dynamic>>[]
              : await _serviceOrderRepository.getProviderServiceOrderRows(
                  providerId,
                  status: statusFilter,
                ),
        );
    } catch (_) {
      errorMessage = 'No se pudieron cargar las solicitudes.';
    } finally {
      isLoading = false;
    }
  }

  @action
  void initializeRequestStatus(String status) => currentStatus = status;

  @action
  Future<bool> changeStatus({
    required String serviceOrderId,
    required ServiceOrderStatus status,
  }) async {
    isSubmitting = true;
    errorMessage = null;
    try {
      if (status == ServiceOrderStatus.inProgress &&
          currentStatus == ServiceOrderStatus.pending.databaseValue) {
        await _serviceOrderRepository.updateStatus(
          serviceOrderId: serviceOrderId,
          status: ServiceOrderStatus.accepted,
        );
        currentStatus = ServiceOrderStatus.accepted.databaseValue;
      }
      await _serviceOrderRepository.updateStatus(
        serviceOrderId: serviceOrderId,
        status: status,
      );
      currentStatus = status.databaseValue;
      return true;
    } catch (_) {
      errorMessage = 'No se pudo actualizar la solicitud.';
      return false;
    } finally {
      isSubmitting = false;
    }
  }
}
