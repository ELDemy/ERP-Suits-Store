/// Signed-in employee profile used for tenancy, attribution, and offline login.
final class ActiveEmployeeEntity {
  const ActiveEmployeeEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    required this.roleId,
    required this.name,
    this.username,
    this.phone,
    this.authUserId,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String roleId;
  final String name;
  final String? username;
  final String? phone;
  final String? authUserId;
}

/// Active app authentication session (cloud or offline password verification).
final class AuthSessionEntity {
  const AuthSessionEntity({
    required this.employee,
    required this.deviceId,
    this.email,
    this.needsCloudReauth = false,
    this.unlockedOffline = false,
  });

  final ActiveEmployeeEntity employee;
  final String deviceId;
  final String? email;

  /// True when signed in locally/offline or the Supabase refresh token is
  /// missing/expired/revoked and the user must sign in online to sync.
  final bool needsCloudReauth;

  /// True when the app verified the user locally via the offline hash.
  final bool unlockedOffline;

  AuthSessionEntity copyWith({
    ActiveEmployeeEntity? employee,
    String? email,
    bool? needsCloudReauth,
    bool? unlockedOffline,
  }) =>
      AuthSessionEntity(
        employee: employee ?? this.employee,
        deviceId: deviceId,
        email: email ?? this.email,
        needsCloudReauth: needsCloudReauth ?? this.needsCloudReauth,
        unlockedOffline: unlockedOffline ?? this.unlockedOffline,
      );
}
