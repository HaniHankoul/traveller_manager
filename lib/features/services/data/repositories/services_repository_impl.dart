import 'package:traveller_manager/core/error/failures.dart';
import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/services/data/datasources/services_local_datasource.dart';
import 'package:traveller_manager/features/services/domain/entities/service_entities.dart';
import 'package:traveller_manager/features/services/domain/repositories/services_repository.dart';

class ServicesRepositoryImpl implements ServicesRepository {
  final ServicesLocalDataSource localDataSource;
  const ServicesRepositoryImpl(this.localDataSource);

  @override
  Future<Result<TripServicesBundle>> getServicesForTrip(String tripId) async {
    try {
      final hotel = await localDataSource.getHotelForTrip(tripId);
      final transfer = await localDataSource.getTransferForTrip(tripId);
      final linked = await localDataSource.getLinkedServicesForTrip(tripId);
      return SuccessResult(
        TripServicesBundle(hotel: hotel, transfer: transfer, linkedServices: linked),
      );
    } catch (e) {
      return FailureResult(DatabaseFailure('Unable to load services: $e'));
    }
  }

  @override
  Future<Result<LinkedServiceEntity>> linkService({
    required String tripId,
    required String serviceType,
    required String providerName,
    required String reservationRef,
  }) async {
    try {
      if (providerName.trim().isEmpty || reservationRef.trim().isEmpty) {
        return const FailureResult(
          ValidationFailure('Enter partner name and reservation reference.'),
        );
      }
      final created = await localDataSource.insertLinkedService(
        tripId: tripId,
        serviceType: serviceType,
        providerName: providerName,
        reservationRef: reservationRef,
      );
      return SuccessResult(created);
    } catch (e) {
      return FailureResult(DatabaseFailure('Could not link service: $e'));
    }
  }

  @override
  Future<Result<void>> submitTransferChange({
    required String tripId,
    required String transferId,
    required String actionType,
    String? requestedDate,
    String? requestedTime,
  }) async {
    try {
      await localDataSource.recordTransferChangeRequest(
        tripId: tripId,
        transferId: transferId,
        actionType: actionType,
        requestedDate: requestedDate,
        requestedTime: requestedTime,
      );
      return const SuccessResult(null);
    } catch (e) {
      return FailureResult(DatabaseFailure('Could not submit request: $e'));
    }
  }
}
