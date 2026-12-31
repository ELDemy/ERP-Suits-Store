final class EmailSignInParams {
  const EmailSignInParams({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}

final class UsernameSignInParams {
  const UsernameSignInParams({
    required this.username,
    required this.password,
  });

  final String username;
  final String password;
}
