import 'package:traveller_manager/core/database/app_database.dart';
import 'package:traveller_manager/features/updates/data/models/update_message_model.dart';

abstract class UpdatesLocalDataSource {
  Future<List<UpdateMessageModel>> getUpdates();
  Future<void> markAsRead(String messageId);
}

class UpdatesLocalDataSourceImpl implements UpdatesLocalDataSource {
  final AppDatabase appDatabase;
  const UpdatesLocalDataSourceImpl(this.appDatabase);

  @override
  Future<List<UpdateMessageModel>> getUpdates() async {
    final db = await appDatabase.database;
    final rows = await db.query('update_messages');
    return rows.map(UpdateMessageModel.fromMap).toList();
  }

  @override
  Future<void> markAsRead(String messageId) async {
    final db = await appDatabase.database;
    await db.update(
      'update_messages',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }
}
