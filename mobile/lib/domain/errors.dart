sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Tu sesión expiró. Inicia sesión de nuevo.']);
}

class InvalidCredentialsException extends AppException {
  const InvalidCredentialsException() : super('Correo o contraseña incorrectos.');
}

class EmailTakenException extends AppException {
  const EmailTakenException() : super('Ese correo ya está registrado.');
}

class NotFoundException extends AppException {
  const NotFoundException([super.message = 'No se encontró el recurso solicitado.']);
}

class InvalidInputException extends AppException {
  const InvalidInputException([super.message = 'Los datos enviados no son válidos.']);
}

class NetworkException extends AppException {
  const NetworkException() : super('No se pudo conectar con el servidor. Revisa tu conexión.');
}

class ServerException extends AppException {
  const ServerException([super.message = 'Ocurrió un error en el servidor. Inténtalo más tarde.']);
}
