class ContactModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String? notes;
  final DateTime createdAt;

  ContactModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.notes,
    required this.createdAt,
  });

  factory ContactModel.fromMap(String id, Map<String, dynamic> map) {
    return ContactModel(
      id: id,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}