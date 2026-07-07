import 'category_model.dart';
import 'gallery_model.dart';
import 'review_model.dart';

class CourseModel {
  final int id;
  final String name;
  final String? description;
  final String? address;
  final String? phone;
  final double? price; // Harga bertipe double untuk keamanan parse
  final String? facilities;
  final String? operatingHours;
  final double? apiRating; // Rating bertipe double untuk keamanan parse
  final String? thumbnail; // Full URL dari Laravel asset()
  final CategoryModel? category;
  final List<GalleryModel> galleries;
  final List<ReviewModel> reviews;
  final String? createdAt;
  final String? updatedAt;

  CourseModel({
    required this.id,
    required this.name,
    this.description,
    this.address,
    this.phone,
    this.price,
    this.facilities,
    this.operatingHours,
    this.apiRating,
    this.thumbnail,
    this.category,
    this.galleries = const [],
    this.reviews = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// Rata-rata rating dari semua review
  double get averageRating {
    if (reviews.isNotEmpty) {
      final total = reviews.fold<double>(0, (sum, r) => sum + r.rating);
      return double.parse((total / reviews.length).toStringAsFixed(1));
    }
    
    // Gunakan fallback ke rating API jika ulasan belum dimuat
    if (apiRating != null) {
      return apiRating!;
    }
    
    return 0.0;
  }

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      price: json['price'] != null
          ? (json['price'] is num
              ? (json['price'] as num).toDouble()
              : double.tryParse(json['price'].toString()))
          : null,
      facilities: json['facilities'] as String?,
      operatingHours: json['operating_hours'] as String?,
      apiRating: json['rating'] != null
          ? (json['rating'] is num
              ? (json['rating'] as num).toDouble()
              : double.tryParse(json['rating'].toString()))
          : null,
      thumbnail: json['thumbnail'] as String?,
      category: json['category'] != null && json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      galleries: json['galleries'] is List
          ? (json['galleries'] as List)
              .map((i) => GalleryModel.fromJson(i as Map<String, dynamic>))
              .toList()
          : [],
      reviews: json['reviews'] is List
          ? (json['reviews'] as List)
              .map((i) => ReviewModel.fromJson(i as Map<String, dynamic>))
              .toList()
          : [],
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'address': address,
      'phone': phone,
      'price': price,
      'facilities': facilities,
      'operating_hours': operatingHours,
      'rating': apiRating,
      'thumbnail': thumbnail,
      'category': category?.toJson(),
      'galleries': galleries.map((e) => e.toJson()).toList(),
      'reviews': reviews.map((e) => e.toJson()).toList(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
