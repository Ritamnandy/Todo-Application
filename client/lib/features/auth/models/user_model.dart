/// Authenticated user model returned by the backend.
class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.avatarUrl,
    this.createdAt,
    this.emailVerified = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String? avatarUrl;
  final DateTime? createdAt;
  final bool emailVerified;

  /// Initials derived from the full name, used for avatar placeholders.
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    if (fullName.isNotEmpty) return fullName[0].toUpperCase();
    return 'U';
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? json['_id'] ?? '') as String,
      fullName: (json['fullName'] ?? json['name'] ?? '') as String,
      email: (json['email'] ?? '') as String,
      avatarUrl:
          (json['avatarUrl'] ?? json['avatar'] ?? json['profileImage'])
              as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      emailVerified:
          (json['emailVerified'] ?? json['isVerified'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt?.toIso8601String(),
      'emailVerified': emailVerified,
    };
  }

  @override
  String toString() => 'UserModel(id: $id, email: $email)';
}
