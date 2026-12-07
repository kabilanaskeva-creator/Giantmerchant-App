/// Authenticated sales representative profile.
class EmployeeModel {
  const EmployeeModel({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.email,
    required this.territory,
  });

  final String id;
  final String name;
  final String role;
  final String phone;
  final String email;
  final String territory;

  String get initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'G';
    return trimmed[0].toUpperCase();
  }

  EmployeeModel copyWith({
    String? id,
    String? name,
    String? role,
    String? phone,
    String? email,
    String? territory,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      territory: territory ?? this.territory,
    );
  }
}
