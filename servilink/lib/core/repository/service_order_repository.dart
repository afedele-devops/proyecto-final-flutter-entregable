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

  Future<List<Map<String, dynamic>>> getClientServiceOrderRows(String clientId);

  Future<List<ServiceOrderModel>> getProviderServiceOrders(String providerId);

  Future<List<Map<String, dynamic>>> getProviderServiceOrderRows(
    String providerId, {
    String? status,
  });

  Future<List<Map<String, dynamic>>> getClientDashboardOrders(String clientId);

  Future<List<Map<String, dynamic>>> getProviderDashboardOrders(
    String providerId,
  );

  Future<ServiceOrderModel> updateStatus({
    required String serviceOrderId,
    required ServiceOrderStatus status,
  });
}
