class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phoneNumber;
  final bool isActive;
  final List<String> roles;
  final String? primaryRole;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    required this.isActive,
    required this.roles,
    this.primaryRole,
  });

  bool hasRole(String role) => roles.contains(role);
  bool get isAdmin => hasRole('administrator');
  bool get isPegawai => hasRole('pegawai');
  bool get isTeknisi => hasRole('teknisi');
  bool get canAccessFinance => isAdmin || isPegawai;
  bool get canAccessProfitLoss => isAdmin;

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == '1' || normalized == 'true';
    }
    return false;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final roleList = rawRoles is List
        ? rawRoles
            .where((r) => r != null)
            .map((r) => r is Map ? (r['name']?.toString() ?? '') : r.toString())
            .where((r) => r.isNotEmpty)
            .toList()
        : <String>[];

    return UserModel(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString(),
      isActive: _parseBool(json['is_active']),
      roles: roleList,
      primaryRole: json['primary_role']?.toString() ??
          (roleList.isNotEmpty ? roleList.first : null),
    );
  }
}
