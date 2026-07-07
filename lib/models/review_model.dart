import 'user_model.dart';

class ReviewModel {
  final int id;
  final double rating;
  final String comment;
  final UserModel? user;
  final String? createdAt;

  ReviewModel({
    required this.id,
    required this.rating,
    required this.comment,
    this.user,
    this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      comment: (json['comment'] as String?) ?? '',
      user: json['user'] != null && json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rating': rating,
      'comment': comment,
      'user': user?.toJson(),
      'created_at': createdAt,
    };
  }
}
