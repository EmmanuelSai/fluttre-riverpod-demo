import '../models/auth_model.dart';
import 'auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';



class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl(this._remote);

  @override
  Future<({String token, User user})> login({
    required String username,
    required String password,
  }) async {
    final result = await _remote.login(
      username: username,
      password: password,
    );
    return (token: result.token, user: result.user);
  }
}

