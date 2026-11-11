class RatingModel {
  const RatingModel({
    this.id,
    required this.serviceOrderId,
    required this.clientId,
    required this.providerId,
    required this.score,
    this.comment,
    this.createdAt,
  }) : assert(score >= 1 && score <= 5);

  /// Rating row ID. Supabase generates it when the rating is created.
  final String? id;
  final String serviceOrderId;
  final String clientId;
  final String providerId;
  final int score;
  final String? comment;
  final DateTime? createdAt;

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    final score = (json['score'] as num).toInt();
    if (score < 1 || score > 5) {
      throw FormatException('Puntaje de calificación inválido: $score');
    }

    final createdAtValue = json['created_at'] as String?;

    return RatingModel(
      id: json['id'] as String,
      serviceOrderId: json['service_order_id'] as String,
      clientId: json['client_id'] as String,
      providerId: json['provider_id'] as String,
      score: score,
      comment: json['comment'] as String?,
      createdAt: createdAtValue == null ? null : DateTime.parse(createdAtValue),
    );
  }

  /// Serializes the rating row. Supabase supplies the ID and timestamp when
  /// they are omitted during insertion.
  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'service_order_id': serviceOrderId,
    'client_id': clientId,
    'provider_id': providerId,
    'score': score,
    'comment': comment,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
  };
}
