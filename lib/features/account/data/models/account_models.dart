import 'package:traveller_manager/features/account/domain/entities/account_entities.dart';

class NotificationPrefsModel extends NotificationPrefsEntity {
  const NotificationPrefsModel({
    required super.userId,
    required super.pushEnabled,
    required super.flightChanges,
    required super.assistanceUpdates,
    required super.delayPredictions,
  });

  factory NotificationPrefsModel.fromMap(Map<String, dynamic> map) {
    return NotificationPrefsModel(
      userId: map['user_id'] as String,
      pushEnabled: (map['push_enabled'] as int? ?? 1) == 1,
      flightChanges: (map['flight_changes'] as int? ?? 1) == 1,
      assistanceUpdates: (map['assistance_updates'] as int? ?? 1) == 1,
      delayPredictions: (map['delay_predictions'] as int? ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'push_enabled': pushEnabled ? 1 : 0,
        'flight_changes': flightChanges ? 1 : 0,
        'assistance_updates': assistanceUpdates ? 1 : 0,
        'delay_predictions': delayPredictions ? 1 : 0,
      };
}

class BookingAccessModel extends BookingAccessEntity {
  const BookingAccessModel({
    required super.id,
    required super.tripId,
    required super.flightNumber,
    required super.travelerName,
    required super.maskedEmail,
    required super.recipientEmail,
    required super.direction,
    required super.status,
    required super.permissionsSummary,
  });

  factory BookingAccessModel.fromMap(Map<String, dynamic> map) {
    return BookingAccessModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      flightNumber: map['flight_number'] as String,
      travelerName: map['traveler_name'] as String,
      maskedEmail: map['masked_email'] as String,
      recipientEmail: map['recipient_email'] as String,
      direction: map['direction'] as String,
      status: map['status'] as String,
      permissionsSummary: map['permissions_summary'] as String,
    );
  }
}
