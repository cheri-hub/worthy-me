import '../../../../core/errors/failure.dart';
import '../entities/auth_user.dart';

abstract class AuthRepository {
  AsyncEither<AuthUser> signIn({
    required String email,
    required String password,
  });

  AsyncEither<AuthUser> signUp({
    required String email,
    required String password,
  });

  AsyncEither<void> signOut();

  Future<String?> getStoredToken();
}
