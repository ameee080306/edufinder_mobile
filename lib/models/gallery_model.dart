class GalleryModel {
  final int id;
  final String? image; // Full URL from Laravel asset()
  final String? createdAt;

  GalleryModel({
    required this.id,
    this.image,
    this.createdAt,
  });

  factory GalleryModel.fromJson(Map<String, dynamic> json) {
    return GalleryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      // GalleryResource returns 'image' key with full URL
      image: json['image'] as String? ?? json['image_path'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'created_at': createdAt,
    };
  }
}
