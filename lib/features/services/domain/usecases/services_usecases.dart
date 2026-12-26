import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/services/domain/entities/service_entities.dart';
import 'package:traveller_manager/features/services/domain/repositories/services_repository.dart';

class GetServicesForTripUseCase {
  final ServicesRepository repository;
  const GetServicesForTripUseCase(this.repository);
  Future<Result<TripServicesBundle>> call(String tripId) =>
      repository.getServicesForTrip(tripId);
}

class LinkServiceUseCase {
  final ServicesRepository repository;
  const LinkServiceUseCase(this.repository);
  Future<Result<LinkedServiceEntity>> call({
    required String tripId,
    required String serviceType,
    required String providerName,
    required String reservationRef,
  }) =>
      repository.linkService(
        tripId: tripId,
        serviceType: serviceType,
        providerName: providerName,
        reservationRef: reservationRef,
      );
}

class SubmitTransferChangeUseCase {
  final ServicesRepository repository;
  const SubmitTransferChangeUseCase(this.repository);
  Future<Result<void>> call({
    required String tripId,
    required String transferId,
    required String actionType,
    String? requestedDate,
    String? requestedTime,
  }) =>
      repository.submitTransferChange(
        tripId: tripId,
        transferId: transferId,
        actionType: actionType,
        requestedDate: requestedDate,
        requestedTime: requestedTime,
      );
}
