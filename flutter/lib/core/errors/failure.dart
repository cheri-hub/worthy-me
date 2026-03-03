import 'package:fpdart/fpdart.dart';

export 'package:fpdart/fpdart.dart' show Either, Left, Right;

sealed class Failure {
  const Failure(this.message);
  final String message;

  String toUserMessage() => message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure(
      [super.message = 'Erro de conexão. Verifique sua internet.']);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Erro no servidor. Tente novamente.']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Recurso não encontrado.']);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(
      [super.message = 'Sessão expirada. Faça login novamente.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(this.errors) : super('Dados inválidos.');
  final List<String> errors;

  @override
  String toUserMessage() => errors.join('\n');
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Algo deu errado. Tente novamente.']);
}

typedef AsyncEither<T> = Future<Either<Failure, T>>;
