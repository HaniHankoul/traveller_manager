import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/assistance/domain/entities/assistance_entities.dart';
import 'package:traveller_manager/features/assistance/domain/repositories/assistance_repository.dart';

class GetCasesForTripUseCase {
  final AssistanceRepository repository;
  const GetCasesForTripUseCase(this.repository);
  Future<Result<List<AssistanceCaseEntity>>> call(String tripId) =>
      repository.getCasesForTrip(tripId);
}

class GetRequestsForCaseUseCase {
  final AssistanceRepository repository;
  const GetRequestsForCaseUseCase(this.repository);
  Future<Result<List<PartnerRequestEntity>>> call(String caseId) =>
      repository.getRequestsForCase(caseId);
}

class UpdatePartnerRequestStatusUseCase {
  final AssistanceRepository repository;
  const UpdatePartnerRequestStatusUseCase(this.repository);
  Future<Result<void>> call(String requestId, String status) =>
      repository.updateRequestStatus(requestId, status);
}
