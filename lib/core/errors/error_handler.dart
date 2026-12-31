import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';

import 'app_error.dart';
import 'result.dart';

/// Centralized exception-to-[AppError] translator used by repository
/// implementations via [safeCall].
AppError mapExceptionToAppError(Object error) => switch (error) {
      AppError e => e,
      SqliteException e => _mapSqliteException(e),
      SocketException _ => const NoInternetError(),
      TimeoutException _ => const RequestTimeoutError(),
      FormatException _ => const SerializationError(),
      RangeError _ => ValidationError.invalidAmount,
      ArgumentError _ => ValidationError.invalidInput,
      StateError e when e.message.contains('local_sync_state') =>
        LocalError.syncNotProvisioned,
      _ => LocalError.unknown,
    };

AppError _mapSqliteException(SqliteException error) {
  final code = error.extendedResultCode;
  final primary = error.resultCode;
  if (primary == 19 ||
      code == 19 ||
      code == 275 ||
      code == 787 ||
      code == 1555 ||
      code == 2067) {
    return LocalError.databaseConstraint;
  }
  if (primary == 13) return LocalError.databaseFull;
  if (primary == 11 || primary == 26) return LocalError.databaseCorrupt;
  if (primary == 10) return LocalError.databaseIo;
  return LocalError.databaseError;
}

/// Runs an asynchronous repository call and returns a typed [Result].
Future<Result<T>> safeCall<T>(Future<T> Function() action) async {
  try {
    return Success(await action());
  } catch (error, stackTrace) {
    assert(() {
      if (error is! AppError) {
        // ignore: avoid_print
        print('[safeCall] Unexpected error: $error\n$stackTrace');
      }
      return true;
    }());
    return Failure(mapExceptionToAppError(error));
  }
}
