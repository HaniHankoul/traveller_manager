import 'package:traveller_manager/core/error/failures.dart';
import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/account/data/datasources/account_local_datasource.dart';
import 'package:traveller_manager/features/account/domain/entities/account_entities.dart';
import 'package:traveller_manager/features/account/domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  final AccountLocalDataSource localDataSource;
  const AccountRepositoryImpl(this.localDataSource);

  @override
  Future<Result<void>> updateContactEmail(String userId, String contactEmail) async {
    try {
      if (!contactEmail.contains('@')) {
        return const FailureResult(ValidationFailure('Enter a valid contact email.'));
      }
      await localDataSource.updateContactEmail(userId, contactEmail);
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to update contact email: $e'));
    }
  }

  @override
  Future<Result<void>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      if (newPassword.length < 8) {
        return const FailureResult(
          ValidationFailure('New password must be at least 8 characters.'),
        );
      }
      final ok = await localDataSource.verifyAndUpdatePassword(
        userId,
        currentPassword,
        newPassword,
      );
      if (!ok) {
        return const FailureResult(AuthFailure('Current password is incorrect.'));
      }
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to change password: $e'));
    }
  }

  @override
  Future<Result<NotificationPrefsEntity>> getNotificationPrefs(String userId) async {
    try {
      return SuccessResult(await localDataSource.getNotificationPrefs(userId));
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to load preferences: $e'));
    }
  }

  @override
  Future<Result<NotificationPrefsEntity>> updateNotificationPrefs(
    NotificationPrefsEntity prefs,
  ) async {
    try {
      return SuccessResult(await localDataSource.saveNotificationPrefs(prefs));
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to save preferences: $e'));
    }
  }

  @override
  Future<Result<List<BookingAccessEntity>>> getBookingAccessList() async {
    try {
      return SuccessResult(await localDataSource.getBookingAccessList());
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to load shared bookings: $e'));
    }
  }

  @override
  Future<Result<BookingAccessEntity>> grantAccess({
    required String tripId,
    required String flightNumber,
    required String recipientEmail,
  }) async {
    try {
      if (!recipientEmail.contains('@')) {
        return const FailureResult(ValidationFailure('Enter a valid recipient email.'));
      }
      return SuccessResult(
        await localDataSource.grantAccess(
          tripId: tripId,
          flightNumber: flightNumber,
          recipientEmail: recipientEmail,
        ),
      );
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to grant access: $e'));
    }
  }

  @override
  Future<Result<void>> revokeAccess(String accessId) async {
    try {
      await localDataSource.revokeAccess(accessId);
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to revoke access: $e'));
    }
  }
}
