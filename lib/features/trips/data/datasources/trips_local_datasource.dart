import 'package:sqflite/sqflite.dart';
import 'package:traveller_manager/core/database/app_database.dart';
import 'package:traveller_manager/features/trips/data/models/trip_models.dart';

/// Local SQLite datasource for Trips, Flight History, Predictions, and Weather.
/// Future API integration: introduce `TripsRemoteDataSource` and sync via `TripsRepositoryImpl`.
abstract class TripsLocalDataSource {
  Future<List<TripModel>> getAllTrips();
  Future<TripModel?> getTripById(String tripId);
  Future<List<FlightHistoryEventModel>> getFlightHistory(String tripId);
  Future<DelayPredictionModel?> getDelayPrediction(String tripId);
  Future<List<WeatherReportModel>> getWeatherReports(String tripId);
  Future<TripModel> insertLinkedBooking({
    required String airline,
    required String bookingRef,
    required String passengerName,
  });
}

class TripsLocalDataSourceImpl implements TripsLocalDataSource {
  final AppDatabase appDatabase;
  const TripsLocalDataSourceImpl(this.appDatabase);

  @override
  Future<List<TripModel>> getAllTrips() async {
    final db = await appDatabase.database;
    final rows = await db.query('trips');
    return rows.map(TripModel.fromMap).toList();
  }

  @override
  Future<TripModel?> getTripById(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query('trips', where: 'id = ?', whereArgs: [tripId], limit: 1);
    if (rows.isEmpty) return null;
    return TripModel.fromMap(rows.first);
  }

  @override
  Future<List<FlightHistoryEventModel>> getFlightHistory(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'flight_history',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'sort_order ASC',
    );
    return rows.map(FlightHistoryEventModel.fromMap).toList();
  }

  @override
  Future<DelayPredictionModel?> getDelayPrediction(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'delay_predictions',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DelayPredictionModel.fromMap(rows.first);
  }

  @override
  Future<List<WeatherReportModel>> getWeatherReports(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query(
      'weather_reports',
      where: 'trip_id = ?',
      whereArgs: [tripId],
    );
    if (rows.isEmpty) {
      // Fallback to route weather for JY 214 if querying managed or linked DAM->IST trip
      final fallback = await db.query('weather_reports', where: 'trip_id = ?', whereArgs: ['trip_jy214_mira']);
      return fallback.map(WeatherReportModel.fromMap).toList();
    }
    return rows.map(WeatherReportModel.fromMap).toList();
  }

  @override
  Future<TripModel> insertLinkedBooking({
    required String airline,
    required String bookingRef,
    required String passengerName,
  }) async {
    final db = await appDatabase.database;
    final trip = TripModel(
      id: 'trip_jy221_${bookingRef.toLowerCase()}',
      flightNumber: 'JY 221',
      airline: airline.trim(),
      bookingRef: bookingRef.trim().toUpperCase(),
      passengerName: passengerName.trim(),
      isManaged: false,
      originCode: 'DAM',
      originCity: 'Damascus',
      destinationCode: 'IST',
      destinationCity: 'Istanbul',
      departureDate: '29 Dec',
      scheduledDeparture: '08:00',
      scheduledArrival: '10:00',
      actualArrival: '10:00',
      status: 'On time',
      category: 'upcoming',
      delayMinutes: 0,
    );
    await db.insert('trips', trip.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    return trip;
  }
}
