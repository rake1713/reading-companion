sealed class ApiException implements Exception {
  const ApiException();
}

class NoConnectionException extends ApiException {
  const NoConnectionException();
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

class NotFoundException extends ApiException {
  const NotFoundException();
}

class ClientException extends ApiException {
  const ClientException(this.status);
  final int status;
}

class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;
}
