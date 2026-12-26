import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/updates/domain/entities/update_message_entity.dart';
import 'package:traveller_manager/features/updates/domain/repositories/updates_repository.dart';

class GetUpdatesUseCase {
  final UpdatesRepository repository;
  const GetUpdatesUseCase(this.repository);
  Future<Result<List<UpdateMessageEntity>>> call() => repository.getUpdates();
}

class MarkUpdateReadUseCase {
  final UpdatesRepository repository;
  const MarkUpdateReadUseCase(this.repository);
  Future<Result<void>> call(String id) => repository.markAsRead(id);
}
