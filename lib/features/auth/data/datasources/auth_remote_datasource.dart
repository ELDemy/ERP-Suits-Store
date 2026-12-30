import '../../domain/entities/auth_entities.dart';

enum SessionRefreshOutcome {
  refreshed,
  offline,
  reauthRequired,
  noSession,
}

final class RemoteAuthResult {
  const RemoteAuthResult({
    required this.employee,
    required this.email,
  });

  final ActiveEmployeeEntity employee;
  final String email;
}

abstract interface class AuthRemoteDataSource {
  bool get hasSession;
  String? get currentUserId;
  String? get currentUserEmail;

  Future<RemoteAuthResult> signInWithEmail({
    required String email,
    required String password,
  });

  Future<RemoteAuthResult> signInWithUsername({
    required String username,
    required String password,
  });

  Future<ActiveEmployeeEntity?> fetchEmployeeByAuthUserId(String authUserId);

  Future<SessionRefreshOutcome> refreshSession();

  Future<void> signOut();
}

