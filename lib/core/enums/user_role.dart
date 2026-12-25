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
