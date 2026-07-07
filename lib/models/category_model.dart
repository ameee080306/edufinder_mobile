class CategoryModel {
  final int id;
  final String name;
  final String? icon;
  final int coursesCount;

  CategoryModel({
    required this.id,
    required this.name,
    this.icon,
    this.coursesCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] ?? '',
      icon: json['icon'],
      coursesCount: (json['courses_count'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'courses_count': coursesCount,
    };
  }
}
