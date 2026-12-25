import 'package:equatable/equatable.dart';

/// Access level of an account.
///
/// Accounts saved before RBAC existed have no stored role and were all
/// admins, so [AppUser.fromJson] treats a missing role as [admin].
enum UserRole {
  admin,
  user;

  bool get isAdmin => this == UserRole.admin;

  String get label => switch (this) {
    UserRole.admin => 'Admin',
    UserRole.user => 'User',
  };
}

/// A locally registered account, persisted in shared_preferences.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    required this.role,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    passwordHash: json['passwordHash'] as String,
    salt: json['salt'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    role: switch (json['role']) {
      'admin' => UserRole.admin,
      'user' => UserRole.user,
      // Records saved before RBAC existed were all admin accounts.
      _ => UserRole.admin,
    },
  );

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;
  final UserRole role;

  bool get isAdmin => role.isAdmin;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'salt': salt,
    'createdAt': createdAt.toIso8601String(),
    'role': role.name,
  };

  AppUser copyWith({
    String? name,
    String? email,
    String? passwordHash,
    String? salt,
    UserRole? role,
  }) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    salt: salt ?? this.salt,
    createdAt: createdAt,
    role: role ?? this.role,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    passwordHash,
    salt,
    createdAt,
    role,
  ];
}
