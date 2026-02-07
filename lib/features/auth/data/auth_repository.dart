import 'auth_models.dart';

abstract class AuthRepository {
  Future<({String token, User user})> login({
    required String username,
    required String password,
  });
}

