import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/trips/domain/entities/trip_entities.dart';
import 'package:traveller_manager/features/trips/domain/repositories/trips_repository.dart';

class GetAllTripsUseCase {
  final TripsRepository repository;
  const GetAllTripsUseCase(this.repository);
  Future<Result<List<TripEntity>>> call() => repository.getAllTrips();
}

class GetTripDetailUseCase {
  final TripsRepository repository;
  const GetTripDetailUseCase(this.repository);
  Future<Result<TripDetailBundle>> call(String tripId) => repository.getTripDetail(tripId);
}

class LinkNewBookingUseCase {
  final TripsRepository repository;
  const LinkNewBookingUseCase(this.repository);
  Future<Result<TripEntity>> call({
    required String airline,
    required String bookingRef,
    required String passengerName,
  }) =>
      repository.linkNewBooking(
        airline: airline,
        bookingRef: bookingRef,
        passengerName: passengerName,
      );
}

class RefreshFlightStatusUseCase {
  final TripsRepository repository;
  const RefreshFlightStatusUseCase(this.repository);
  Future<Result<TripEntity>> call(String tripId) => repository.refreshFlightStatus(tripId);
}
