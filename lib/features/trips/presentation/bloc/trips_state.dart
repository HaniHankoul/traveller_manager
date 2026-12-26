import 'package:equatable/equatable.dart';
import 'package:traveller_manager/features/trips/domain/entities/trip_entities.dart';

enum TripsStatus { initial, loading, loaded, error }

class TripsState extends Equatable {
  final TripsStatus status;
  final List<TripEntity> trips;
  final String selectedCategory; // upcoming | past | cancelled
  final String ownershipFilter; // All | My trips | Managing
  final TripDetailBundle? selectedDetail;
  final TripEntity? lastLinkedTrip;
  final bool isOffline;
  final String? errorMessage;

  const TripsState({
    this.status = TripsStatus.initial,
    this.trips = const [],
    this.selectedCategory = 'upcoming',
    this.ownershipFilter = 'All',
    this.selectedDetail,
    this.lastLinkedTrip,
    this.isOffline = false,
    this.errorMessage,
  });

  List<TripEntity> get filteredTrips {
    return trips.where((t) {
      if (t.category != selectedCategory) return false;
      if (ownershipFilter == 'My trips' && t.isManaged) return false;
      if (ownershipFilter == 'Managing' && !t.isManaged) return false;
      return true;
    }).toList();
  }

  TripEntity? get primaryUpcomingTrip {
    for (final t in trips) {
      if (t.id == 'trip_jy214_mira') return t;
    }
    final upcoming = trips.where((t) => t.category == 'upcoming' && !t.isManaged).toList();
    return upcoming.isNotEmpty ? upcoming.first : null;
  }

  TripsState copyWith({
    TripsStatus? status,
    List<TripEntity>? trips,
    String? selectedCategory,
    String? ownershipFilter,
    TripDetailBundle? selectedDetail,
    TripEntity? lastLinkedTrip,
    bool? isOffline,
    String? errorMessage,
  }) {
    return TripsState(
      status: status ?? this.status,
      trips: trips ?? this.trips,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      ownershipFilter: ownershipFilter ?? this.ownershipFilter,
      selectedDetail: selectedDetail ?? this.selectedDetail,
      lastLinkedTrip: lastLinkedTrip ?? this.lastLinkedTrip,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        trips,
        selectedCategory,
        ownershipFilter,
        selectedDetail,
        lastLinkedTrip,
        isOffline,
        errorMessage,
      ];
}
