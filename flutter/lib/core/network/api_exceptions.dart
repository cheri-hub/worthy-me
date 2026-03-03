import 'package:dio/dio.dart';
import '../errors/failure.dart';

extension DioExceptionExtension on DioException {
  AppException toAppException() {
    return switch (type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        const AppException.network('Tempo de conexão esgotado.'),
      DioExceptionType.connectionError =>
        const AppException.network('Sem conexão com a internet.'),
      DioExceptionType.badResponse => _fromStatusCode(response?.statusCode),
      _ => const AppException.unknown(),
    };
  }

  AppException _fromStatusCode(int? statusCode) {
    return switch (statusCode) {
      null => const AppException.unknown(),
      401 => const AppException.unauthorized(),
      403 => const AppException.forbidden(),
      404 => const AppException.notFound(),
      422 => AppException.validation(
          _extractErrors(response?.data),
        ),
      >= 500 => const AppException.server(),
      _ => const AppException.unknown(),
    };
  }

  List<String> _extractErrors(dynamic data) {
    if (data is Map && data['errors'] is List) {
      return List<String>.from(data['errors'] as List);
    }
    return ['Erro desconhecido.'];
  }
}

sealed class AppException implements Exception {
  const AppException();

  const factory AppException.network(String message) = _NetworkException;
  const factory AppException.server() = _ServerException;
  const factory AppException.unauthorized() = _UnauthorizedException;
  const factory AppException.forbidden() = _ForbiddenException;
  const factory AppException.notFound() = _NotFoundException;
  const factory AppException.validation(List<String> errors) =
      _ValidationException;
  const factory AppException.unknown() = _UnknownException;
}

final class _NetworkException extends AppException {
  const _NetworkException(this.message);
  final String message;
}

final class _ServerException extends AppException {
  const _ServerException();
}

final class _UnauthorizedException extends AppException {
  const _UnauthorizedException();
}

final class _ForbiddenException extends AppException {
  const _ForbiddenException();
}

final class _NotFoundException extends AppException {
  const _NotFoundException();
}

final class _ValidationException extends AppException {
  const _ValidationException(this.errors);
  final List<String> errors;
}

final class _UnknownException extends AppException {
  const _UnknownException();
}

extension AppExceptionFailure on AppException {
  Failure toFailure() => switch (this) {
        _NetworkException(:final message) => NetworkFailure(message),
        _ServerException() => const ServerFailure(),
        _UnauthorizedException() => const UnauthorizedFailure(),
        _ForbiddenException() => const UnauthorizedFailure('Acesso negado.'),
        _NotFoundException() => const NotFoundFailure(),
        _ValidationException(:final errors) => ValidationFailure(errors),
        _UnknownException() => const UnknownFailure(),
      };
}
