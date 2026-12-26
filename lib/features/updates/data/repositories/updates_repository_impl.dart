import 'package:traveller_manager/core/error/failures.dart';
import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/updates/data/datasources/updates_local_datasource.dart';
import 'package:traveller_manager/features/updates/domain/entities/update_message_entity.dart';
import 'package:traveller_manager/features/updates/domain/repositories/updates_repository.dart';

class UpdatesRepositoryImpl implements UpdatesRepository {
  final UpdatesLocalDataSource localDataSource;
  const UpdatesRepositoryImpl(this.localDataSource);

  @override
  Future<Result<List<UpdateMessageEntity>>> getUpdates() async {
    try {
      return SuccessResult(await localDataSource.getUpdates());
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to load updates: $e'));
    }
  }

  @override
  Future<Result<void>> markAsRead(String messageId) async {
    try {
      await localDataSource.markAsRead(messageId);
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to mark update read: $e'));
    }
  }
}
