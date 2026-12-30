/// Signed-in employee profile used for tenancy, attribution, and offline unlock.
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
    this.hasLocalPin = false,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String roleId;
  final String name;
  final String? username;
  final String? phone;
  final String? authUserId;
  final bool hasLocalPin;

  ActiveEmployeeEntity copyWith({
    bool? hasLocalPin,
    String? username,
  }) =>
      ActiveEmployeeEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        roleId: roleId,
        name: name,
        username: username ?? this.username,
        phone: phone,
        authUserId: authUserId,
        hasLocalPin: hasLocalPin ?? this.hasLocalPin,
      );
}

/// Active app authentication session (cloud or offline PIN unlock).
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

  /// True when a local PIN unlocked the app but the Supabase refresh token is
  /// missing/expired/revoked and the user must sign in again online to sync.
  final bool needsCloudReauth;

  /// True when the app unlocked via local PIN while offline/unable to refresh.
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

