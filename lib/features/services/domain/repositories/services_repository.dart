import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/services/domain/entities/service_entities.dart';

abstract class ServicesRepository {
  Future<Result<TripServicesBundle>> getServicesForTrip(String tripId);
  Future<Result<LinkedServiceEntity>> linkService({
    required String tripId,
    required String serviceType,
    required String providerName,
    required String reservationRef,
  });
  Future<Result<void>> submitTransferChange({
    required String tripId,
    required String transferId,
    required String actionType, // Reschedule | Cancel
    String? requestedDate,
    String? requestedTime,
  });
}
