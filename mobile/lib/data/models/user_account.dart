import 'json_utils.dart';

class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.passengerCategory,
    this.phone,
    this.role = 'user',
    this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String? phone;
  final String passengerCategory;
  final String role;
  final DateTime? createdAt;

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: asString(json['id'], fallback: 'local-user'),
      name: asString(json['name'] ?? json['full_name'], fallback: 'Passenger'),
      email: asString(json['email']),
      phone: asNullableString(json['phone']),
      passengerCategory: asString(
        json['passenger_category'] ?? json['category'],
        fallback: 'regular',
      ),
      role: asString(json['role'], fallback: 'user'),
      createdAt: asDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'passenger_category': passengerCategory,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  UserAccount copyWith({
    String? name,
    String? email,
    String? phone,
    String? passengerCategory,
    String? role,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      passengerCategory: passengerCategory ?? this.passengerCategory,
      role: role ?? this.role,
      createdAt: createdAt,
    );
  }
}

class DemoAccount {
  const DemoAccount({
    required this.user,
    required this.passwordHash,
  });

  final UserAccount user;
  final String passwordHash;

  factory DemoAccount.fromJson(Map<String, dynamic> json) {
    return DemoAccount(
      user: UserAccount.fromJson(asMap(json['user'])),
      passwordHash: asString(json['password_hash']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'user': user.toJson(),
      'password_hash': passwordHash,
    };
  }
}
