import 'package:mobx/mobx.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/repository/service_order_repository.dart';

part 'client_service_orders_view_model.g.dart';

class ClientServiceOrdersViewModel = _ClientServiceOrdersViewModel
    with _$ClientServiceOrdersViewModel;

abstract class _ClientServiceOrdersViewModel with Store {
  _ClientServiceOrdersViewModel(this._serviceOrderRepository);

  final ServiceOrderRepository _serviceOrderRepository;

  @observable
  ObservableList<Map<String, dynamic>> requests = ObservableList.of([]);

  @observable
  String statusFilter = 'Todos';

  @observable
  bool isLoading = false;

  @observable
  bool isSubmitting = false;

  @observable
  String? errorMessage;

  @computed
  List<Map<String, dynamic>> get filteredRequests {
    if (statusFilter == 'Todos') return requests.toList(growable: false);
    return requests
        .where((row) => _statusLabel(row['status'] as String?) == statusFilter)
        .toList(growable: false);
  }

  @action
  Future<void> loadClientRequests(String? clientId) async {
    isLoading = true;
    errorMessage = null;
    try {
      requests
        ..clear()
        ..addAll(
          clientId == null || clientId.isEmpty
              ? const <Map<String, dynamic>>[]
              : await _serviceOrderRepository.getClientServiceOrderRows(
                  clientId,
                ),
        );
    } catch (_) {
      errorMessage = 'No se cargaron tus solicitudes. Intenta de nuevo.';
    } finally {
      isLoading = false;
    }
  }

  @action
  void selectStatusFilter(String value) => statusFilter = value;

  @action
  Future<bool> createRequest({
    required String clientId,
    required String providerId,
    required String specialtyId,
    required String description,
    required String address,
  }) async {
    isSubmitting = true;
    errorMessage = null;
    try {
      await _serviceOrderRepository.createServiceOrder(
        clientId: clientId,
        providerId: providerId,
        specialtyId: specialtyId,
        description: description,
        address: address,
      );
      return true;
    } catch (_) {
      errorMessage = 'No se pudo enviar la solicitud. Intenta de nuevo.';
      return false;
    } finally {
      isSubmitting = false;
    }
  }

  @action
  Future<bool> cancelRequest(String requestId) async {
    isSubmitting = true;
    errorMessage = null;
    try {
      await _serviceOrderRepository.updateStatus(
        serviceOrderId: requestId,
        status: ServiceOrderStatus.cancelled,
      );
      return true;
    } catch (_) {
      errorMessage = 'No se pudo cancelar la solicitud.';
      return false;
    } finally {
      isSubmitting = false;
    }
  }
}

String _statusLabel(String? status) => switch (status) {
  'PENDING' => 'Pendiente',
  'ACCEPTED' => 'Aceptada',
  'IN_PROGRESS' => 'En curso',
  'COMPLETED' => 'Completada',
  'CANCELLED' => 'Cancelada',
  'REJECTED' => 'Rechazada',
  _ => 'Solicitud',
};
