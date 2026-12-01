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

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final roleList = rawRoles is List
        ? rawRoles.map((r) => r.toString()).toList()
        : <String>[];

    return UserModel(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      roles: roleList,
      primaryRole: json['primary_role']?.toString() ??
          (roleList.isNotEmpty ? roleList.first : null),
    );
  }
}

