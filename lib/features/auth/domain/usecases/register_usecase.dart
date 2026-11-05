import 'package:bizos/features/auth/data/models/user_model.dart';
import 'package:bizos/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase({required this.repository});

  Future<UserModel> execute({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    return await repository.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
  }
}
