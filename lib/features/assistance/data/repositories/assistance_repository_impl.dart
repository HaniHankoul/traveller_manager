import 'package:traveller_manager/core/error/failures.dart';
import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/assistance/data/datasources/assistance_local_datasource.dart';
import 'package:traveller_manager/features/assistance/domain/entities/assistance_entities.dart';
import 'package:traveller_manager/features/assistance/domain/repositories/assistance_repository.dart';

class AssistanceRepositoryImpl implements AssistanceRepository {
  final AssistanceLocalDataSource localDataSource;
  const AssistanceRepositoryImpl(this.localDataSource);

  @override
  Future<Result<List<AssistanceCaseEntity>>> getCasesForTrip(String tripId) async {
    try {
      return SuccessResult(await localDataSource.getCasesForTrip(tripId));
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to load assistance cases: $e'));
    }
  }

  @override
  Future<Result<List<PartnerRequestEntity>>> getRequestsForCase(String caseId) async {
    try {
      return SuccessResult(await localDataSource.getRequestsForCase(caseId));
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to load partner requests: $e'));
    }
  }

  @override
  Future<Result<List<PartnerRequestEntity>>> getAllRequestsForTrip(String tripId) async {
    try {
      return SuccessResult(await localDataSource.getAllRequestsForTrip(tripId));
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to load requests: $e'));
    }
  }

  @override
  Future<Result<void>> updateRequestStatus(String requestId, String status) async {
    try {
      await localDataSource.updateRequestStatus(requestId, status);
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to update request status: $e'));
    }
  }
}
