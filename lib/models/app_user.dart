enum UserRole { admin, viewer }

class SessionUser {
  const SessionUser({
    required this.userId,
    required this.email,
    required this.role,
  });

  final String userId;
  final String email;
  final UserRole role;
}

class RegisteredUser {
  const RegisteredUser({
    required this.userId,
    required this.email,
    required this.password,
  });

  final String userId;
  final String email;
  final String password;
}
