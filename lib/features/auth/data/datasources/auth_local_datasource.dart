import 'package:sqflite/sqlite_api.dart';
import 'package:traveller_manager/core/database/app_database.dart';
import 'package:traveller_manager/features/auth/data/models/user_model.dart';

/// Local SQLite datasource for Auth.
/// Future API integration: add `AuthRemoteDataSource` and coordinate in `AuthRepositoryImpl`.
abstract class AuthLocalDataSource {
  Future<UserModel?> getSignedInUser();
  Future<UserModel?> findByCredentials(String email, String password);
  Future<UserModel> createUser({
    required String fullName,
    required String email,
    required String password,
  });
  Future<void> setSignedIn(String userId);
  Future<void> updatePassword(String email, String newPassword);
  Future<void> signOutAll();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final AppDatabase appDatabase;
  const AuthLocalDataSourceImpl(this.appDatabase);

  @override
  Future<UserModel?> getSignedInUser() async {
    final db = await appDatabase.database;
    final rows = await db.query('users', where: 'is_signed_in = 1', limit: 1);
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<UserModel?> findByCredentials(String email, String password) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = LOWER(?) AND password = ?',
      whereArgs: [email.trim(), password],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  @override
  Future<UserModel> createUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final db = await appDatabase.database;
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : fullName
              .trim()
              .substring(0, fullName.trim().length >= 2 ? 2 : 1)
              .toUpperCase();
    final id = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = UserModel(
      id: id,
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      contactEmail: email.trim().toLowerCase(),
      initials: initials,
      isSignedIn: true,
    );
    await db.update('users', {'is_signed_in': 0});
    await db.insert(
      'users',
      user.toMap(password: password),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.insert('notification_prefs', {
      'user_id': id,
      'push_enabled': 1,
      'flight_changes': 1,
      'assistance_updates': 1,
      'delay_predictions': 1,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    return user;
  }

  @override
  Future<void> setSignedIn(String userId) async {
    final db = await appDatabase.database;
    await db.update('users', {'is_signed_in': 0});
    await db.update(
      'users',
      {'is_signed_in': 1},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  @override
  Future<void> updatePassword(String email, String newPassword) async {
    final db = await appDatabase.database;
    await db.update(
      'users',
      {'password': newPassword},
      where: 'LOWER(email) = LOWER(?)',
      whereArgs: [email.trim()],
    );
  }

  @override
  Future<void> signOutAll() async {
    final db = await appDatabase.database;
    await db.update('users', {'is_signed_in': 0});
  }
}
