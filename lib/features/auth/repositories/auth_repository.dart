import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _service = AuthService();

  // Cadastro de usuário
  Future<void> registerUser(UserModel user) async {
    await _service.registerUser(user);
  }

  // Login de usuário
  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _service.login(
      email: email,
      password: password,
    );
  }
}