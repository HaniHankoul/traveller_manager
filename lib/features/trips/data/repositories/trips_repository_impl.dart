import 'package:traveller_manager/core/error/failures.dart';
import 'package:traveller_manager/core/error/result.dart';
import 'package:traveller_manager/features/trips/data/datasources/trips_local_datasource.dart';
import 'package:traveller_manager/features/trips/domain/entities/trip_entities.dart';
import 'package:traveller_manager/features/trips/domain/repositories/trips_repository.dart';

class TripsRepositoryImpl implements TripsRepository {
  final TripsLocalDataSource localDataSource;
  const TripsRepositoryImpl(this.localDataSource);

  @override
  Future<Result<List<TripEntity>>> getAllTrips() async {
    try {
      final trips = await localDataSource.getAllTrips();
      return SuccessResult(trips);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to load trips: $e'));
    }
  }

  @override
  Future<Result<TripDetailBundle>> getTripDetail(String tripId) async {
    try {
      final trip = await localDataSource.getTripById(tripId);
      if (trip == null) {
        return const FailureResult(NotFoundFailure('Trip not found.'));
      }
      final history = await localDataSource.getFlightHistory(tripId);
      final prediction = await localDataSource.getDelayPrediction(tripId);
      final weather = await localDataSource.getWeatherReports(tripId);
      return SuccessResult(
        TripDetailBundle(
          trip: trip,
          history: history,
          prediction: prediction,
          weather: weather,
        ),
      );
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to load trip details: $e'));
    }
  }

  @override
  Future<Result<TripEntity>> linkNewBooking({
    required String airline,
    required String bookingRef,
    required String passengerName,
  }) async {
    try {
      if (airline.trim().isEmpty || bookingRef.trim().length < 5 || passengerName.trim().isEmpty) {
        return const FailureResult(
          ValidationFailure('Enter airline, 6-character booking reference, and passenger name.'),
        );
      }
      final trip = await localDataSource.insertLinkedBooking(
        airline: airline,
        bookingRef: bookingRef,
        passengerName: passengerName,
      );
      return SuccessResult(trip);
    } catch (e) {
      return FailureResult(DatabaseFailure('Failed to link booking: $e'));
    }
  }

  @override
  Future<Result<TripEntity>> refreshFlightStatus(String tripId) async {
    try {
      final trip = await localDataSource.getTripById(tripId);
      if (trip == null) {
        return const FailureResult(NotFoundFailure('Trip not found.'));
      }
      return SuccessResult(trip);
    } catch (e) {
      return FailureResult(DatabaseFailure('Refresh failed: $e'));
    }
  }
}
