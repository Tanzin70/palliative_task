class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? avatarUrl;
  final String token;
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    required this.token,
  });
  factory UserModel.fromJson(Map<String, dynamic> json, String token) {
    final user = json['user'] ?? json;
    return UserModel(
      id: (user['id'] ?? 'USR-101').toString(),
      name: user['name'] ?? 'Healthcare Staff',
      email: user['email'] ?? '',
      role: user['role'] ?? 'Palliative Specialist',
      avatarUrl: user['avatarUrl'],
      token: token,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'avatarUrl': avatarUrl,
      'token': token,
    };
  }
}
