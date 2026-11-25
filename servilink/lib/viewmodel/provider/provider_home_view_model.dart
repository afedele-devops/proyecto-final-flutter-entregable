import 'package:mobx/mobx.dart';

import 'package:servilink/core/repository/provider_repository.dart';
import 'package:servilink/core/repository/service_order_repository.dart';

part 'provider_home_view_model.g.dart';

class ProviderHomeViewModel = _ProviderHomeViewModel
    with _$ProviderHomeViewModel;

abstract class _ProviderHomeViewModel with Store {
  _ProviderHomeViewModel(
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
  String? errorMessage;

  @computed
  List<Map<String, dynamic>> get pendingOrders => orders
      .where((order) => order['status'] == 'PENDING')
      .toList(growable: false);

  @computed
  List<Map<String, dynamic>> get activeOrders => orders
      .where((order) => order['status'] == 'IN_PROGRESS')
      .toList(growable: false);

  @computed
  int get pendingCount => pendingOrders.length;

  @computed
  int get activeCount => activeOrders.length;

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
}
