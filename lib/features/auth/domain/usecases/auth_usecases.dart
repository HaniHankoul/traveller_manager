import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/auth/domain/entities/user_entity.dart';
import 'package:traveller_manager/features/auth/domain/repositories/auth_repository.dart';

class GetSignedInUserUseCase {
  final AuthRepository repository;
  const GetSignedInUserUseCase(this.repository);
  Future<Result<UserEntity?>> call() => repository.getSignedInUser();
}

class SignInUseCase {
  final AuthRepository repository;
  const SignInUseCase(this.repository);
  Future<Result<UserEntity>> call({required String email, required String password}) =>
      repository.signIn(email: email, password: password);
}

class SignUpUseCase {
  final AuthRepository repository;
  const SignUpUseCase(this.repository);
  Future<Result<UserEntity>> call({
    required String fullName,
    required String email,
    required String password,
  }) =>
      repository.signUp(fullName: fullName, email: email, password: password);
}

class VerifyCodeUseCase {
  final AuthRepository repository;
  const VerifyCodeUseCase(this.repository);
  Future<Result<bool>> call(String code) => repository.verifyCode(code: code);
}

class ResetPasswordUseCase {
  final AuthRepository repository;
  const ResetPasswordUseCase(this.repository);
  Future<Result<void>> call({required String email, required String newPassword}) =>
      repository.resetPassword(email: email, newPassword: newPassword);
}

class SignOutUseCase {
  final AuthRepository repository;
  const SignOutUseCase(this.repository);
  Future<Result<void>> call() => repository.signOut();
}
