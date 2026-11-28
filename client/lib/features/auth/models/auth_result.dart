import 'package:client/features/auth/models/user_model.dart';

/// Result of a successful authentication call, including tokens.
class AuthResult {
  const AuthResult({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final UserModel user;
  final String accessToken;
  final String refreshToken;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    // The API's standard response envelope stores the login payload in data.
    final nested = json['data'];
    final payload = nested is Map ? nested.cast<String, dynamic>() : json;
    return AuthResult(
      user: UserModel.fromJson(
        (payload['user'] as Map?)?.cast<String, dynamic>() ?? payload,
      ),
      accessToken: (payload['accessToken'] ?? payload['token'] ?? '') as String,
      refreshToken: (payload['refreshToken'] ?? '') as String,
    );
  }
}
