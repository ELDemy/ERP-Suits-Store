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

final class PinUnlockParams {
  const PinUnlockParams({
    required this.username,
    required this.pin,
  });

  final String username;
  final String pin;
}

final class SetPinParams {
  const SetPinParams({
    required this.orgId,
    required this.employeeId,
    required this.branchId,
    required this.deviceId,
    required this.pin,
  });

  final String orgId;
  final String employeeId;
  final String branchId;
  final String deviceId;
  final String pin;
}

