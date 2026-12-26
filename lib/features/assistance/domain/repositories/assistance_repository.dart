import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/assistance/domain/entities/assistance_entities.dart';

abstract class AssistanceRepository {
  Future<Result<List<AssistanceCaseEntity>>> getCasesForTrip(String tripId);
  Future<Result<List<PartnerRequestEntity>>> getRequestsForCase(String caseId);
  Future<Result<List<PartnerRequestEntity>>> getAllRequestsForTrip(String tripId);
  Future<Result<void>> updateRequestStatus(String requestId, String status);
}
