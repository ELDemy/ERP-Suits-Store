/// Pure Dart typed error hierarchy for domain, data, local, and remote layers.
///
/// Never embed display strings or `BuildContext` here — map errors to
/// localized AR/EN messages in `lib/shared/errors/error_mapper.dart`.
library;

/// Strongly typed entity identifier used in [NotFoundError] (no magic strings).
enum AppEntityType {
  customer,
  productCategory,
  productColor,
  product,
  productVariant,
  physicalUnit,
  order,
  orderLine,
  cashSession,
  tailoringJob,
  laundryJob,
  attachment,
}

/// Strongly typed state-transition error codes used in [InvalidStateError].
enum InvalidStateCode {
  cashSessionAlreadyOpen,
  cashSessionAlreadyClosed,
  lineNotBooked,
  lineNotHandedOver,
  orderAlreadyHandedOver,
  unitNotAvailable,
}

sealed class AppError {}

/// Expected business rule errors returned during local or remote operations.
sealed class BusinessError implements AppError {
  const BusinessError();
}

final class NotFoundError extends BusinessError {
  const NotFoundError({required this.entity, required this.id});

  final AppEntityType entity;
  final String id;
}

final class DuplicateBarcodeError extends BusinessError {
  const DuplicateBarcodeError({
    required this.barcode,
    required this.existingUnitId,
  });

  final String barcode;
  final String existingUnitId;
}

final class DuplicateColorError extends BusinessError {
  const DuplicateColorError({
    required this.name,
    required this.existingColorId,
  });

  final String name;
  final String existingColorId;
}

final class RentalOverlapError extends BusinessError {
  const RentalOverlapError({
    required this.physicalUnitId,
    required this.conflictingOrderLineId,
    required this.blockedFrom,
    required this.blockedTo,
  });

  final String physicalUnitId;
  final String conflictingOrderLineId;
  final String blockedFrom;
  final String blockedTo;
}

final class HandoverGateError extends BusinessError {
  const HandoverGateError({
    required this.orderId,
    required this.orderLineId,
    required this.orderBalance,
    required this.securityDeposit,
    required this.depositHeld,
  });

  final String orderId;
  final String orderLineId;
  final int orderBalance;
  final int securityDeposit;
  final int depositHeld;
}

final class InvalidStateError extends BusinessError {
  const InvalidStateError(this.code);

  final InvalidStateCode code;
}

/// Remote transport and server errors (used by Supabase sync in Slice 3).
sealed class RemoteError implements AppError {
  const RemoteError();
}

final class NoInternetError extends RemoteError {
  const NoInternetError();
}

final class RequestTimeoutError extends RemoteError {
  const RequestTimeoutError();
}

final class SerializationError extends RemoteError {
  const SerializationError();
}

final class HttpStatusError extends RemoteError {
  const HttpStatusError({required this.statusCode, this.serverMessage});

  final int statusCode;
  final String? serverMessage;
}

final class DeviceRevokedError extends RemoteError {
  const DeviceRevokedError({required this.deviceId});

  final String deviceId;
}

final class InvalidCredentialsError implements AppError {
  const InvalidCredentialsError();
}

final class EmployeeNotLinkedError implements AppError {
  const EmployeeNotLinkedError();
}

final class OfflineLoginNotAvailableError implements AppError {
  const OfflineLoginNotAvailableError();
}

final class UsernameLoginUnavailableError implements AppError {
  const UsernameLoginUnavailableError();
}

final class AuthLockedError implements AppError {
  const AuthLockedError({required this.retryAfterSeconds});

  final int retryAfterSeconds;
}

final class SyncNotConfiguredError implements AppError {
  const SyncNotConfiguredError();
}

enum ValidationError implements AppError {
  requiredField,
  invalidPhoneNumber,
  invalidAmount,
  invalidDiscount,
  invalidInput,
}

enum LocalError implements AppError {
  media,
  databaseConstraint,
  databaseFull,
  databaseCorrupt,
  databaseIo,
  databaseError,
  syncNotProvisioned,
  unknown,
}
