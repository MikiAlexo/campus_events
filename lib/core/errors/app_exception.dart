/// Base exception for domain and data-layer errors shown in the UI.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// Error raised by REST API calls or connectivity failures.
final class NetworkException extends AppException {
  const NetworkException(
    super.message, {
    this.statusCode,
    super.cause,
  });

  final int? statusCode;
}

/// Error raised by authentication or authorization failures.
final class AuthException extends AppException {
  const AuthException(super.message, {super.cause});
}

/// Error raised by local persistence (Drift / SharedPreferences) failures.
final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}
