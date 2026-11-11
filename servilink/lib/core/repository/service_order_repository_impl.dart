import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:servilink/core/constants/app_enums.dart';
import 'package:servilink/core/model/service_order_model.dart';
import 'package:servilink/core/repository/service_order_repository.dart';

class ServiceOrderRepositoryImpl implements ServiceOrderRepository {
  ServiceOrderRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<ServiceOrderModel> createServiceOrder({
    required String clientId,
    required String providerId,
    required String specialtyId,
    required String description,
    required String address,
  }) async {
    final row = await _client
        .from('service_orders')
        .insert({
          'client_id': clientId,
          'provider_id': providerId,
          'specialty_id': specialtyId,
          'description': description,
          'address': address,
          'status': ServiceOrderStatus.pending.databaseValue,
        })
        .select()
        .single();

    return ServiceOrderModel.fromJson(row);
  }

  @override
  Future<List<ServiceOrderModel>> getClientServiceOrders(String clientId) {
    return _getServiceOrdersBy('client_id', clientId);
  }

  @override
  Future<List<ServiceOrderModel>> getProviderServiceOrders(String providerId) {
    return _getServiceOrdersBy('provider_id', providerId);
  }

  Future<List<ServiceOrderModel>> _getServiceOrdersBy(
    String column,
    String id,
  ) async {
    final rows = await _client
        .from('service_orders')
        .select()
        .eq(column, id)
        .order('created_at', ascending: false);

    return rows
        .map((row) => ServiceOrderModel.fromJson(row))
        .toList(growable: false);
  }

  @override
  Future<ServiceOrderModel> updateStatus({
    required String serviceOrderId,
    required ServiceOrderStatus status,
  }) async {
    final row = await _client
        .from('service_orders')
        .update({'status': status.databaseValue})
        .eq('id', serviceOrderId)
        .select()
        .single();

    return ServiceOrderModel.fromJson(row);
  }
}
