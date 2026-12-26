import 'package:traveller_manager/core/error/failures.dart';
import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:traveller_manager/features/auth/domain/entities/user_entity.dart';
import 'package:traveller_manager/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;
  const AuthRepositoryImpl(this.localDataSource);

  @override
  Future<Result<UserEntity?>> getSignedInUser() async {
    try {
      final user = await localDataSource.getSignedInUser();
      return SuccessResult(user);
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to check session: $e'));
    }
  }

  @override
  Future<Result<UserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      if (!email.contains('@')) {
        return const FailureResult(ValidationFailure('Enter a valid email address.'));
      }
      if (password.length < 8) {
        return const FailureResult(
          ValidationFailure('Password must be at least 8 characters.'),
        );
      }
      final user = await localDataSource.findByCredentials(email, password);
      if (user == null) {
        return const FailureResult(
          AuthFailure('Email or password did not match. Try mira@example.com / Journey!2026'),
        );
      }
      await localDataSource.setSignedIn(user.id);
      return SuccessResult(user.copyWith(isSignedIn: true));
    } catch (e) {
      return FailureResult(DatabaseFailure('Sign-in failed: $e'));
    }
  }

  @override
  Future<Result<UserEntity>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      if (fullName.trim().length < 2) {
        return const FailureResult(ValidationFailure('Enter your full name.'));
      }
      if (!email.contains('@')) {
        return const FailureResult(ValidationFailure('Enter a valid email address.'));
      }
      if (password.length < 8) {
        return const FailureResult(
          ValidationFailure('Use at least 8 characters for your password.'),
        );
      }
      final user = await localDataSource.createUser(
        fullName: fullName,
        email: email,
        password: password,
      );
      return SuccessResult(user);
    } catch (e) {
      return FailureResult(DatabaseFailure('Could not create account: $e'));
    }
  }

  @override
  Future<Result<bool>> verifyCode({required String code}) async {
    final cleaned = code.trim();
    if (cleaned.length != 6 || int.tryParse(cleaned) == null) {
      return const FailureResult(ValidationFailure('Enter the 6-digit verification code.'));
    }
    return const SuccessResult(true);
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    try {
      if (newPassword.length < 8) {
        return const FailureResult(
          ValidationFailure('Password must be at least 8 characters.'),
        );
      }
      await localDataSource.updatePassword(email, newPassword);
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Could not reset password: $e'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await localDataSource.signOutAll();
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Could not sign out: $e'));
    }
  }
}
