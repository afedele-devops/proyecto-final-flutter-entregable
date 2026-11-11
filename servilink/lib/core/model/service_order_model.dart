import 'package:servilink/core/constants/app_enums.dart';

class ServiceOrderModel {
  const ServiceOrderModel({
    required this.id,
    required this.clientId,
    required this.providerId,
    required this.specialtyId,
    required this.description,
    required this.address,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String clientId;
  final String providerId;
  final String specialtyId;
  final String description;
  final String address;
  final ServiceOrderStatus status;
  final DateTime createdAt;

  factory ServiceOrderModel.fromJson(Map<String, dynamic> json) {
    return ServiceOrderModel(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      providerId: json['provider_id'] as String,
      specialtyId: json['specialty_id'] as String,
      description: json['description'] as String,
      address: json['address'] as String,
      status: _statusFromDatabase(json['status']),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'client_id': clientId,
    'provider_id': providerId,
    'specialty_id': specialtyId,
    'description': description,
    'address': address,
    'status': status.databaseValue,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}

ServiceOrderStatus _statusFromDatabase(Object? value) {
  return switch (value) {
    'PENDING' => ServiceOrderStatus.pending,
    'ACCEPTED' => ServiceOrderStatus.accepted,
    'IN_PROGRESS' => ServiceOrderStatus.inProgress,
    'COMPLETED' => ServiceOrderStatus.completed,
    'CANCELLED' => ServiceOrderStatus.cancelled,
    'REJECTED' => ServiceOrderStatus.rejected,
    _ => throw FormatException(
      'Estado de orden de servicio desconocido: $value',
    ),
  };
}
