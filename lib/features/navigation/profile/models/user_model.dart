class UserModel {
  final int id;
  final String name;
  final String? username;
  final String email;
  final String? role;
  final String? avatarUrl;
  final String? birthDate;
  final String? gender;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.name,
    this.username,
    required this.email,
    this.role,
    this.avatarUrl,
    this.birthDate,
    this.gender,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString(),
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      birthDate: json['birth_date']?.toString(),
      gender: json['gender']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}