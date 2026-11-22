class AuthUser {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String role;

  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.role,
  });

  factory AuthUser.fromApiResponse(Map<String, dynamic> response) {
    final dynamic data = response['data'];

    final Map<String, dynamic> user;

    if (data is Map && data['user'] is Map) {
      user = Map<String, dynamic>.from(data['user']);
    } else if (data is Map) {
      user = Map<String, dynamic>.from(data);
    } else {
      throw const FormatException('Format data pengguna tidak valid.');
    }

    final dynamic rawProfile = user['profile'];

    final profile = rawProfile is Map
        ? Map<String, dynamic>.from(rawProfile)
        : <String, dynamic>{};

    return AuthUser(
      id: user['id']?.toString() ?? '',
      email: user['email']?.toString() ?? '',
      fullName: profile['full_name']?.toString() ?? '',
      phone: profile['phone']?.toString() ?? '',
      role: profile['role']?.toString() ?? 'warga',
    );
  }
}
