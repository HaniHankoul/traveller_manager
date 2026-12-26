import 'package:equatable/equatable.dart';

class NotificationPrefsEntity extends Equatable {
  final String userId;
  final bool pushEnabled;
  final bool flightChanges;
  final bool assistanceUpdates;
  final bool delayPredictions;

  const NotificationPrefsEntity({
    required this.userId,
    required this.pushEnabled,
    required this.flightChanges,
    required this.assistanceUpdates,
    required this.delayPredictions,
  });

  NotificationPrefsEntity copyWith({
    bool? pushEnabled,
    bool? flightChanges,
    bool? assistanceUpdates,
    bool? delayPredictions,
  }) {
    return NotificationPrefsEntity(
      userId: userId,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      flightChanges: flightChanges ?? this.flightChanges,
      assistanceUpdates: assistanceUpdates ?? this.assistanceUpdates,
      delayPredictions: delayPredictions ?? this.delayPredictions,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        pushEnabled,
        flightChanges,
        assistanceUpdates,
        delayPredictions,
      ];
}

class BookingAccessEntity extends Equatable {
  final String id;
  final String tripId;
  final String flightNumber;
  final String travelerName;
  final String maskedEmail;
  final String recipientEmail;
  final String direction; // shared_by_me | managing_for_others
  final String status; // Active | Revoked
  final String permissionsSummary;

  const BookingAccessEntity({
    required this.id,
    required this.tripId,
    required this.flightNumber,
    required this.travelerName,
    required this.maskedEmail,
    required this.recipientEmail,
    required this.direction,
    required this.status,
    required this.permissionsSummary,
  });

  @override
  List<Object?> get props => [
        id,
        tripId,
        flightNumber,
        travelerName,
        maskedEmail,
        recipientEmail,
        direction,
        status,
        permissionsSummary,
      ];
}
