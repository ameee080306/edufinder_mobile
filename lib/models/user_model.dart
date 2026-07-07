class UserModel {
  final int id;
  final String name;
  final String email;
  final String? role;
  final String? phone;
  final String? avatar;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.phone,
    this.avatar,
    this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  /// Parsed DateTime from createdAt string
  DateTime? get createdAtDate {
    if (createdAt == null) return null;
    return DateTime.tryParse(createdAt!);
  }

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: json['role'] as String?,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? role,
    String? phone,
    String? avatar,
    String? createdAt,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'avatar': avatar,
      'created_at': createdAt,
    };
  }
}
