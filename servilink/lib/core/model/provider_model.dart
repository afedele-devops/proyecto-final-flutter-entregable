class ProviderModel {
  const ProviderModel({
    this.id,
    required this.userId,
    required this.specialtyId,
    required this.description,
    this.experienceYears = 0,
    this.averageRating,
    this.ratingCount = 0,
  });

  final String? id;
  final String userId;
  final String specialtyId;
  final String description;
  final int experienceYears;
  final double? averageRating;
  final int ratingCount;

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    final averageRatingValue = json['average_rating'] as num?;

    return ProviderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      specialtyId: json['specialty_id'] as String,
      description: json['description'] as String,
      experienceYears: json['experience_years'] as int? ?? 0,

      averageRating: averageRatingValue?.toDouble(),
      ratingCount: json['rating_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'user_id': userId,
    'specialty_id': specialtyId,
    'description': description,
    'experience_years': experienceYears,
  };
}
