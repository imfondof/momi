sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppException: $message${statusCode != null ? ' ($statusCode)' : ''}';
}

class ApiException extends AppException {
  const ApiException(super.message, {super.statusCode});
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class AuthException extends AppException {
  const AuthException(super.message) : super(statusCode: 401);
}

class RateLimitException extends AppException {
  const RateLimitException(super.message) : super(statusCode: 429);
}

class ContentFilterException extends AppException {
  const ContentFilterException(super.message);
}

class DatabaseException extends AppException {
  const DatabaseException(super.message);
}

class StorageException extends AppException {
  const StorageException(super.message);
}
