import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/account/domain/entities/account_entities.dart';

abstract class AccountRepository {
  Future<Result<void>> updateContactEmail(String userId, String contactEmail);
  Future<Result<void>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });
  Future<Result<NotificationPrefsEntity>> getNotificationPrefs(String userId);
  Future<Result<NotificationPrefsEntity>> updateNotificationPrefs(
    NotificationPrefsEntity prefs,
  );
  Future<Result<List<BookingAccessEntity>>> getBookingAccessList();
  Future<Result<BookingAccessEntity>> grantAccess({
    required String tripId,
    required String flightNumber,
    required String recipientEmail,
  });
  Future<Result<void>> revokeAccess(String accessId);
}
