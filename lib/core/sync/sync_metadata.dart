import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Acting user/device context captured on every local business write.
///
/// Every mutated row and outbox op stores the acting employee who performed
/// the operation rather than whichever session later uploads it.
final class ActingContext {
  const ActingContext({
    required this.orgId,
    required this.branchId,
    required this.employeeId,
    required this.deviceId,
    this.clock,
  });

  final String orgId;
  final String branchId;
  final String employeeId;
  final String deviceId;
  final DateTime Function()? clock;

  DateTime nowUtc() => (clock?.call() ?? DateTime.now()).toUtc();

  String nowIso() => nowUtc().toIso8601String();

  static String newId() => _uuid.v4();
}

