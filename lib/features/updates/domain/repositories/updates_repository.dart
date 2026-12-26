import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/updates/domain/entities/update_message_entity.dart';

abstract class UpdatesRepository {
  Future<Result<List<UpdateMessageEntity>>> getUpdates();
  Future<Result<void>> markAsRead(String messageId);
}
