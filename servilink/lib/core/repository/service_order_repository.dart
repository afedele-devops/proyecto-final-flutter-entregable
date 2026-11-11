import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/model/service_order_model.dart';

abstract interface class ServiceOrderRepository {
  Future<ServiceOrderModel> createServiceOrder({
    required String clientId,
    required String providerId,
    required String specialtyId,
    required String description,
    required String address,
  });

  Future<List<ServiceOrderModel>> getClientServiceOrders(String clientId);

  Future<List<ServiceOrderModel>> getProviderServiceOrders(String providerId);

  Future<ServiceOrderModel> updateStatus({
    required String serviceOrderId,
    required ServiceOrderStatus status,
  });
}
