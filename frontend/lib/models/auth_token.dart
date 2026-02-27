class AuthToken {
  final String accessToken;
  final String refreshToken;
  final String role;
  final String? username;
  final String? email;

  AuthToken({
    required this.accessToken,
    required this.refreshToken,
    required this.role,
    this.username,
    this.email,
  });

  factory AuthToken.fromJson(Map<String, dynamic> json) {
    final userData = json['user'] as Map<String, dynamic>?;
    return AuthToken(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      role: json['role']?.toString() ?? 'USER',
      username: userData?['username']?.toString(),
      email: userData?['email']?.toString(),
    );
  }
}
