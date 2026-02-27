class AuthToken {
  final String accessToken;
  final String refreshToken;
  final String role;

  AuthToken({
    required this.accessToken,
    required this.refreshToken,
    required this.role,
  });

  factory AuthToken.fromJson(Map<String, dynamic> json) {
    return AuthToken(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      role: json['role']?.toString() ?? 'USER',
    );
  }
}
