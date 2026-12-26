import 'package:sqflite/sqflite.dart';
import 'package:traveller_manager/core/database/app_database.dart';
import 'package:traveller_manager/features/account/data/models/account_models.dart';
import 'package:traveller_manager/features/account/domain/entities/account_entities.dart';

abstract class AccountLocalDataSource {
  Future<void> updateContactEmail(String userId, String contactEmail);
  Future<bool> verifyAndUpdatePassword(String userId, String currentPassword, String newPassword);
  Future<NotificationPrefsModel> getNotificationPrefs(String userId);
  Future<NotificationPrefsModel> saveNotificationPrefs(NotificationPrefsEntity prefs);
  Future<List<BookingAccessModel>> getBookingAccessList();
  Future<BookingAccessModel> grantAccess({
    required String tripId,
    required String flightNumber,
    required String recipientEmail,
  });
  Future<void> revokeAccess(String accessId);
}

class AccountLocalDataSourceImpl implements AccountLocalDataSource {
  final AppDatabase appDatabase;
  const AccountLocalDataSourceImpl(this.appDatabase);

  @override
  Future<void> updateContactEmail(String userId, String contactEmail) async {
    final db = await appDatabase.database;
    await db.update(
      'users',
      {'contact_email': contactEmail.trim().toLowerCase()},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  @override
  Future<bool> verifyAndUpdatePassword(
    String userId,
    String currentPassword,
    String newPassword,
  ) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'users',
      where: 'id = ? AND password = ?',
      whereArgs: [userId, currentPassword],
      limit: 1,
    );
    if (rows.isEmpty) return false;
    await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return true;
  }

  @override
  Future<NotificationPrefsModel> getNotificationPrefs(String userId) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'notification_prefs',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return NotificationPrefsModel(
        userId: userId,
        pushEnabled: true,
        flightChanges: true,
        assistanceUpdates: true,
        delayPredictions: true,
      );
    }
    return NotificationPrefsModel.fromMap(rows.first);
  }

  @override
  Future<NotificationPrefsModel> saveNotificationPrefs(
    NotificationPrefsEntity prefs,
  ) async {
    final db = await appDatabase.database;
    final model = NotificationPrefsModel(
      userId: prefs.userId,
      pushEnabled: prefs.pushEnabled,
      flightChanges: prefs.flightChanges,
      assistanceUpdates: prefs.assistanceUpdates,
      delayPredictions: prefs.delayPredictions,
    );
    await db.insert(
      'notification_prefs',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return model;
  }

  @override
  Future<List<BookingAccessModel>> getBookingAccessList() async {
    final db = await appDatabase.database;
    final rows = await db.query('booking_access', where: "status = 'Active'");
    return rows.map(BookingAccessModel.fromMap).toList();
  }

  @override
  Future<BookingAccessModel> grantAccess({
    required String tripId,
    required String flightNumber,
    required String recipientEmail,
  }) async {
    final db = await appDatabase.database;
    final clean = recipientEmail.trim().toLowerCase();
    final parts = clean.split('@');
    final masked = parts.length == 2 && parts[0].isNotEmpty
        ? '${parts[0][0]}•••@${parts[1]}'
        : clean;
    final id = 'acc_${DateTime.now().millisecondsSinceEpoch}';
    final record = BookingAccessModel(
      id: id,
      tripId: tripId,
      flightNumber: flightNumber,
      travelerName: 'Mira Saleh',
      maskedEmail: masked,
      recipientEmail: clean,
      direction: 'shared_by_me',
      status: 'Active',
      permissionsSummary: 'Can view flight status, hotel, and transfer updates for $flightNumber.',
    );
    await db.insert('booking_access', {
      'id': record.id,
      'trip_id': record.tripId,
      'flight_number': record.flightNumber,
      'traveler_name': record.travelerName,
      'masked_email': record.maskedEmail,
      'recipient_email': record.recipientEmail,
      'direction': record.direction,
      'status': record.status,
      'permissions_summary': record.permissionsSummary,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return record;
  }

  @override
  Future<void> revokeAccess(String accessId) async {
    final db = await appDatabase.database;
    await db.update(
      'booking_access',
      {'status': 'Revoked'},
      where: 'id = ?',
      whereArgs: [accessId],
    );
  }
}
