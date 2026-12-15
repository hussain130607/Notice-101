/// Errors the notice feature can surface. The UI maps these to friendly,
/// translated messages; raw exception text never reaches the screen.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// No connection, timeout, or the request never reached the server.
class NetworkFailure extends NoticeFailure {
  const NetworkFailure();

  @override
  String toString() => 'NetworkFailure';
}

/// The server answered, but with an error status.
class ServerFailure extends NoticeFailure {
  const ServerFailure(this.statusCode);
  final int? statusCode;

  @override
  String toString() => 'ServerFailure($statusCode)';
}

/// Anything else (bad JSON and so on).
class UnexpectedFailure extends NoticeFailure {
  const UnexpectedFailure(this.cause);
  final Object cause;

  @override
  String toString() => 'UnexpectedFailure($cause)';
}
