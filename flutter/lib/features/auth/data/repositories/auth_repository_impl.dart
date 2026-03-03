import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

const _tokenKey = 'jwt_token';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource, this._storage);

  final AuthRemoteDataSource _dataSource;
  final FlutterSecureStorage _storage;

  @override
  AsyncEither<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _dataSource.signIn(email: email, password: password);
      await _storage.write(key: _tokenKey, value: model.token);
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(e.toFailure());
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  @override
  AsyncEither<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _dataSource.signUp(email: email, password: password);
      await _storage.write(key: _tokenKey, value: model.token);
      return Right(model.toEntity());
    } on AppException catch (e) {
      return Left(e.toFailure());
    } on DioException {
      return const Left(NetworkFailure());
    }
  }

  @override
  AsyncEither<void> signOut() async {
    try {
      await _dataSource.signOut();
      await _storage.delete(key: _tokenKey);
      return const Right(null);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } on DioException {
      await _storage.delete(key: _tokenKey);
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<String?> getStoredToken() => _storage.read(key: _tokenKey);
}

final _secureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(),
);

final authDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.watch(dioClientProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authDataSourceProvider),
    ref.watch(_secureStorageProvider),
  );
});
