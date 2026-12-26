import 'package:equatable/equatable.dart';

abstract class TripsEvent extends Equatable {
  const TripsEvent();
  @override
  List<Object?> get props => [];
}

class TripsLoadRequested extends TripsEvent {
  const TripsLoadRequested();
}

class TripsCategoryChanged extends TripsEvent {
  final String category; // upcoming | past | cancelled
  const TripsCategoryChanged(this.category);
  @override
  List<Object?> get props => [category];
}

class TripsOwnershipFilterChanged extends TripsEvent {
  final String filter; // All | My trips | Managing
  const TripsOwnershipFilterChanged(this.filter);
  @override
  List<Object?> get props => [filter];
}

class TripDetailRequested extends TripsEvent {
  final String tripId;
  const TripDetailRequested(this.tripId);
  @override
  List<Object?> get props => [tripId];
}

class TripLinkSubmitted extends TripsEvent {
  final String airline;
  final String bookingRef;
  final String passengerName;
  const TripLinkSubmitted({
    required this.airline,
    required this.bookingRef,
    required this.passengerName,
  });
  @override
  List<Object?> get props => [airline, bookingRef, passengerName];
}

class TripsOfflineToggled extends TripsEvent {
  final bool isOffline;
  const TripsOfflineToggled(this.isOffline);
  @override
  List<Object?> get props => [isOffline];
}
