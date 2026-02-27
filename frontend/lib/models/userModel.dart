class UserModel {
  final String username;
  final String email;
  final String role;

  UserModel({required this.username, required this.email, required this.role});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      username: json['username'] ?? json['name'] ?? 'Unknown',
      email: json['email'] ?? '',
      role: json['role'] ?? 'USER',
    );
  }
}