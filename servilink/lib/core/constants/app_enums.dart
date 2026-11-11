// Enum for user roles in the application
enum UserRole { client, provider }

extension UserRoleDatabaseValue on UserRole {
  String get databaseValue => switch (this) {
    UserRole.client => 'CLIENT',
    UserRole.provider => 'PROVIDER',
  };
}

// Enum for the service request lifecycle.
enum ServiceOrderStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
  rejected,
}

extension ServiceOrderStatusDatabaseValue on ServiceOrderStatus {
  String get databaseValue => switch (this) {
    ServiceOrderStatus.pending => 'PENDING',
    ServiceOrderStatus.accepted => 'ACCEPTED',
    ServiceOrderStatus.inProgress => 'IN_PROGRESS',
    ServiceOrderStatus.completed => 'COMPLETED',
    ServiceOrderStatus.cancelled => 'CANCELLED',
    ServiceOrderStatus.rejected => 'REJECTED',
  };
}
