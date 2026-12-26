import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/account/domain/entities/account_entities.dart';
import 'package:traveller_manager/features/account/domain/repositories/account_repository.dart';

class UpdateContactEmailUseCase {
  final AccountRepository repository;
  const UpdateContactEmailUseCase(this.repository);
  Future<Result<void>> call(String userId, String contactEmail) =>
      repository.updateContactEmail(userId, contactEmail);
}

class ChangePasswordUseCase {
  final AccountRepository repository;
  const ChangePasswordUseCase(this.repository);
  Future<Result<void>> call({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) =>
      repository.changePassword(
        userId: userId,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
}

class GetNotificationPrefsUseCase {
  final AccountRepository repository;
  const GetNotificationPrefsUseCase(this.repository);
  Future<Result<NotificationPrefsEntity>> call(String userId) =>
      repository.getNotificationPrefs(userId);
}

class UpdateNotificationPrefsUseCase {
  final AccountRepository repository;
  const UpdateNotificationPrefsUseCase(this.repository);
  Future<Result<NotificationPrefsEntity>> call(NotificationPrefsEntity prefs) =>
      repository.updateNotificationPrefs(prefs);
}

class GetBookingAccessListUseCase {
  final AccountRepository repository;
  const GetBookingAccessListUseCase(this.repository);
  Future<Result<List<BookingAccessEntity>>> call() => repository.getBookingAccessList();
}

class GrantBookingAccessUseCase {
  final AccountRepository repository;
  const GrantBookingAccessUseCase(this.repository);
  Future<Result<BookingAccessEntity>> call({
    required String tripId,
    required String flightNumber,
    required String recipientEmail,
  }) =>
      repository.grantAccess(
        tripId: tripId,
        flightNumber: flightNumber,
        recipientEmail: recipientEmail,
      );
}

class RevokeBookingAccessUseCase {
  final AccountRepository repository;
  const RevokeBookingAccessUseCase(this.repository);
  Future<Result<void>> call(String accessId) => repository.revokeAccess(accessId);
}
