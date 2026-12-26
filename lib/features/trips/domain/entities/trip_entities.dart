import 'package:equatable/equatable.dart';

class TripEntity extends Equatable {
  final String id;
  final String flightNumber;
  final String airline;
  final String bookingRef;
  final String passengerName;
  final bool isManaged;
  final String originCode;
  final String originCity;
  final String destinationCode;
  final String destinationCity;
  final String departureDate;
  final String scheduledDeparture;
  final String scheduledArrival;
  final String actualArrival;
  final String status;
  final String category; // upcoming | past | cancelled
  final int delayMinutes;
  final String? disruptionReason;

  const TripEntity({
    required this.id,
    required this.flightNumber,
    required this.airline,
    required this.bookingRef,
    required this.passengerName,
    required this.isManaged,
    required this.originCode,
    required this.originCity,
    required this.destinationCode,
    required this.destinationCity,
    required this.departureDate,
    required this.scheduledDeparture,
    required this.scheduledArrival,
    required this.actualArrival,
    required this.status,
    required this.category,
    required this.delayMinutes,
    this.disruptionReason,
  });

  String get maskedBookingRef {
    if (bookingRef.length <= 3) return bookingRef;
    return '•••${bookingRef.substring(bookingRef.length - 3)}';
  }

  bool get isCancelled => category == 'cancelled' || status.toLowerCase().contains('cancel');
  bool get isPast => category == 'past';
  bool get isDelayed => delayMinutes > 0;

  @override
  List<Object?> get props => [
        id,
        flightNumber,
        airline,
        bookingRef,
        passengerName,
        isManaged,
        originCode,
        originCity,
        destinationCode,
        destinationCity,
        departureDate,
        scheduledDeparture,
        scheduledArrival,
        actualArrival,
        status,
        category,
        delayMinutes,
        disruptionReason,
      ];
}

class FlightHistoryEventEntity extends Equatable {
  final String id;
  final String tripId;
  final String timeLabel;
  final String title;
  final String subtitle;

  const FlightHistoryEventEntity({
    required this.id,
    required this.tripId,
    required this.timeLabel,
    required this.title,
    required this.subtitle,
  });

  @override
  List<Object?> get props => [id, tripId, timeLabel, title, subtitle];
}

class DelayPredictionEntity extends Equatable {
  final String tripId;
  final int estimatedDelayMinutes;
  final int delayProbability;
  final int cancellationProbability;
  final String summary;
  final String updatedAt;

  const DelayPredictionEntity({
    required this.tripId,
    required this.estimatedDelayMinutes,
    required this.delayProbability,
    required this.cancellationProbability,
    required this.summary,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        tripId,
        estimatedDelayMinutes,
        delayProbability,
        cancellationProbability,
        summary,
        updatedAt,
      ];
}

class WeatherReportEntity extends Equatable {
  final String id;
  final String tripId;
  final String airportCode;
  final String airportName;
  final int temperatureC;
  final String condition;
  final String windowLabel;
  final int visibilityM;
  final int windMs;
  final String issuedLabel;

  const WeatherReportEntity({
    required this.id,
    required this.tripId,
    required this.airportCode,
    required this.airportName,
    required this.temperatureC,
    required this.condition,
    required this.windowLabel,
    required this.visibilityM,
    required this.windMs,
    required this.issuedLabel,
  });

  @override
  List<Object?> get props => [
        id,
        tripId,
        airportCode,
        airportName,
        temperatureC,
        condition,
        windowLabel,
        visibilityM,
        windMs,
        issuedLabel,
      ];
}

class TripDetailBundle extends Equatable {
  final TripEntity trip;
  final List<FlightHistoryEventEntity> history;
  final DelayPredictionEntity? prediction;
  final List<WeatherReportEntity> weather;

  const TripDetailBundle({
    required this.trip,
    required this.history,
    this.prediction,
    required this.weather,
  });

  @override
  List<Object?> get props => [trip, history, prediction, weather];
}
