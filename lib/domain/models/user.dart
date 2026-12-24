enum UserRole { user, admin }
class User {
  final String id;
  final String name;
  final String phone;
  final UserRole role;
  const User({
    required this.id,
    required this.name,
    required this.phone,
    this.role = UserRole.user,
  });
  bool get isAdmin => role == UserRole.admin;
   Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role.name,
    };
  }

  factory User.fromMap(Map<String, Object?> map) {
    return User(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      role: UserRole.values.byName(map['role'] as String),
    );
  }
}