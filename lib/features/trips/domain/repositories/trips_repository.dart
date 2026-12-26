import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/trips/domain/entities/trip_entities.dart';

abstract class TripsRepository {
  Future<Result<List<TripEntity>>> getAllTrips();
  Future<Result<TripDetailBundle>> getTripDetail(String tripId);
  Future<Result<TripEntity>> linkNewBooking({
    required String airline,
    required String bookingRef,
    required String passengerName,
  });
  Future<Result<TripEntity>> refreshFlightStatus(String tripId);
}
