import '../models/auth_model.dart';

abstract class AuthRepository {
  Future<({String token, User user})> login({
    required String username,
    required String password,
  });
}

