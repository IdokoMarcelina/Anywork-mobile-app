class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, required this.statusCode});

  @override
  String toString() => message;
}

class NetworkException extends ApiException {
  NetworkException()
    : super(message: "No internet connection", statusCode: null);
}

class UnauthorizedException extends ApiException {
  UnauthorizedException() : super(message: 'Unauthorized', statusCode: 401);
}

class ServerException extends ApiException {
  ServerException()
    : super(message: 'Server error, try again later', statusCode: 500);
}
