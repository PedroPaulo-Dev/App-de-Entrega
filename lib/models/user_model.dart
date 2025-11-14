class UserModel {
  final String uid;
  final String? email;
  final String role;
  final String? tenantId;
  final String? name;

  UserModel({
    required this.uid,
    this.email,
    required this.role,
    this.tenantId,
    this.name,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      email: map['email'] as String?,
      role: map['role'] as String? ?? 'cliente',
      tenantId: map['tenantId'] as String?,
      name: map['name'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'tenantId': tenantId,
      'name': name,
    };
  }
}
