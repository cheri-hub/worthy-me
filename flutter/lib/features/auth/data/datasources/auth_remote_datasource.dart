import 'package:dio/dio.dart';
import '../../../../core/network/api_exceptions.dart';
import '../models/auth_user_model.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthUserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/users/sign_in',
        data: {
          'user': {
            'email': email,
            'password': password,
          },
        },
      );

      final data = response.data!;
      final token = response.headers
              .value('authorization')
              ?.replaceFirst('Bearer ', '') ??
          '';

      return AuthUserModel.fromJson({
        ...data['data'] as Map<String, dynamic>,
        'token': token,
      });
    } on DioException catch (e) {
      throw e.toAppException();
    }
  }

  Future<AuthUserModel> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/users',
        data: {
          'user': {
            'email': email,
            'password': password,
            'password_confirmation': password,
          },
        },
      );

      final data = response.data!;
      final token = response.headers
              .value('authorization')
              ?.replaceFirst('Bearer ', '') ??
          '';

      return AuthUserModel.fromJson({
        ...data['data'] as Map<String, dynamic>,
        'token': token,
      });
    } on DioException catch (e) {
      throw e.toAppException();
    }
  }

  Future<void> signOut() async {
    try {
      await _dio.delete<void>('/api/v1/users/sign_out');
    } on DioException catch (e) {
      throw e.toAppException();
    }
  }
}
