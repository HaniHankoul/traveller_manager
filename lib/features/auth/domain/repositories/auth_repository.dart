import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<Result<UserEntity?>> getSignedInUser();
  Future<Result<UserEntity>> signIn({required String email, required String password});
  Future<Result<UserEntity>> signUp({
    required String fullName,
    required String email,
    required String password,
  });
  Future<Result<bool>> verifyCode({required String code});
  Future<Result<void>> resetPassword({required String email, required String newPassword});
  Future<Result<void>> signOut();
}
