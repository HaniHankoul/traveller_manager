import 'package:traveller_manager/features/trips/domain/entities/trip_entities.dart';

class TripModel extends TripEntity {
  const TripModel({
    required super.id,
    required super.flightNumber,
    required super.airline,
    required super.bookingRef,
    required super.passengerName,
    required super.isManaged,
    required super.originCode,
    required super.originCity,
    required super.destinationCode,
    required super.destinationCity,
    required super.departureDate,
    required super.scheduledDeparture,
    required super.scheduledArrival,
    required super.actualArrival,
    required super.status,
    required super.category,
    required super.delayMinutes,
    super.disruptionReason,
  });

  factory TripModel.fromMap(Map<String, dynamic> map) {
    return TripModel(
      id: map['id'] as String,
      flightNumber: map['flight_number'] as String,
      airline: map['airline'] as String,
      bookingRef: map['booking_ref'] as String,
      passengerName: map['passenger_name'] as String,
      isManaged: (map['is_managed'] as int? ?? 0) == 1,
      originCode: map['origin_code'] as String,
      originCity: map['origin_city'] as String,
      destinationCode: map['destination_code'] as String,
      destinationCity: map['destination_city'] as String,
      departureDate: map['departure_date'] as String,
      scheduledDeparture: map['scheduled_departure'] as String,
      scheduledArrival: map['scheduled_arrival'] as String,
      actualArrival: map['actual_arrival'] as String,
      status: map['status'] as String,
      category: map['category'] as String,
      delayMinutes: map['delay_minutes'] as int? ?? 0,
      disruptionReason: map['disruption_reason'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'flight_number': flightNumber,
      'airline': airline,
      'booking_ref': bookingRef,
      'passenger_name': passengerName,
      'is_managed': isManaged ? 1 : 0,
      'origin_code': originCode,
      'origin_city': originCity,
      'destination_code': destinationCode,
      'destination_city': destinationCity,
      'departure_date': departureDate,
      'scheduled_departure': scheduledDeparture,
      'scheduled_arrival': scheduledArrival,
      'actual_arrival': actualArrival,
      'status': status,
      'category': category,
      'delay_minutes': delayMinutes,
      'disruption_reason': disruptionReason,
    };
  }
}

class FlightHistoryEventModel extends FlightHistoryEventEntity {
  const FlightHistoryEventModel({
    required super.id,
    required super.tripId,
    required super.timeLabel,
    required super.title,
    required super.subtitle,
  });

  factory FlightHistoryEventModel.fromMap(Map<String, dynamic> map) {
    return FlightHistoryEventModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      timeLabel: map['time_label'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
    );
  }
}

class DelayPredictionModel extends DelayPredictionEntity {
  const DelayPredictionModel({
    required super.tripId,
    required super.estimatedDelayMinutes,
    required super.delayProbability,
    required super.cancellationProbability,
    required super.summary,
    required super.updatedAt,
  });

  factory DelayPredictionModel.fromMap(Map<String, dynamic> map) {
    return DelayPredictionModel(
      tripId: map['trip_id'] as String,
      estimatedDelayMinutes: map['estimated_delay_minutes'] as int,
      delayProbability: map['delay_probability'] as int,
      cancellationProbability: map['cancellation_probability'] as int,
      summary: map['summary'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}

class WeatherReportModel extends WeatherReportEntity {
  const WeatherReportModel({
    required super.id,
    required super.tripId,
    required super.airportCode,
    required super.airportName,
    required super.temperatureC,
    required super.condition,
    required super.windowLabel,
    required super.visibilityM,
    required super.windMs,
    required super.issuedLabel,
  });

  factory WeatherReportModel.fromMap(Map<String, dynamic> map) {
    return WeatherReportModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      airportCode: map['airport_code'] as String,
      airportName: map['airport_name'] as String,
      temperatureC: map['temperature_c'] as int,
      condition: map['condition'] as String,
      windowLabel: map['window_label'] as String,
      visibilityM: map['visibility_m'] as int,
      windMs: map['wind_ms'] as int,
      issuedLabel: map['issued_label'] as String,
    );
  }
}
