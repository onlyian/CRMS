enum StaffRole {
  manager('records_manager', 'Records Manager'),
  officer('registry_officer', 'Registry Officer');

  const StaffRole(this.code, this.label);
  final String code;
  final String label;
}

class StaffUser {
  const StaffUser(this.id, this.name, this.email, this.role, this.approved);
  final int id;
  final String name;
  final String email;
  final StaffRole role;
  final bool approved;

  factory StaffUser.fromJson(Map<String, dynamic> data) => StaffUser(
    data['id'] as int, data['name'] as String, data['email'] as String,
    StaffRole.values.firstWhere((role) => role.code == data['role']),
    data['approved_at'] != null,
  );
}

