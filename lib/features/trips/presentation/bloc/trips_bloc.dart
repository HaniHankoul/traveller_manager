import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/features/trips/domain/usecases/trips_usecases.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_event.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_state.dart';

class TripsBloc extends Bloc<TripsEvent, TripsState> {
  final GetAllTripsUseCase getAllTrips;
  final GetTripDetailUseCase getTripDetail;
  final LinkNewBookingUseCase linkNewBooking;
  final RefreshFlightStatusUseCase refreshFlightStatus;

  TripsBloc({
    required this.getAllTrips,
    required this.getTripDetail,
    required this.linkNewBooking,
    required this.refreshFlightStatus,
  }) : super(const TripsState()) {
    on<TripsLoadRequested>(_onLoad);
    on<TripsCategoryChanged>(_onCategoryChanged);
    on<TripsOwnershipFilterChanged>(_onFilterChanged);
    on<TripDetailRequested>(_onDetailRequested);
    on<TripLinkSubmitted>(_onLinkSubmitted);
    on<TripsOfflineToggled>(_onOfflineToggled);
  }

  Future<void> _onLoad(TripsLoadRequested event, Emitter<TripsState> emit) async {
    emit(state.copyWith(status: TripsStatus.loading));
    final res = await getAllTrips();
    await res.fold(
      (f) async => emit(state.copyWith(status: TripsStatus.error, errorMessage: f.message)),
      (trips) async {
        final primaryId = trips.any((t) => t.id == 'trip_jy214_mira')
            ? 'trip_jy214_mira'
            : (trips.isNotEmpty ? trips.first.id : null);
        if (primaryId != null) {
          final detailRes = await getTripDetail(primaryId);
          detailRes.fold(
            (_) => emit(state.copyWith(status: TripsStatus.loaded, trips: trips)),
            (detail) => emit(
              state.copyWith(
                status: TripsStatus.loaded,
                trips: trips,
                selectedDetail: detail,
              ),
            ),
          );
        } else {
          emit(state.copyWith(status: TripsStatus.loaded, trips: trips));
        }
      },
    );
  }

  void _onCategoryChanged(TripsCategoryChanged event, Emitter<TripsState> emit) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  void _onFilterChanged(TripsOwnershipFilterChanged event, Emitter<TripsState> emit) {
    emit(state.copyWith(ownershipFilter: event.filter));
  }

  Future<void> _onDetailRequested(
    TripDetailRequested event,
    Emitter<TripsState> emit,
  ) async {
    final res = await getTripDetail(event.tripId);
    res.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (detail) => emit(state.copyWith(selectedDetail: detail)),
    );
  }

  Future<void> _onLinkSubmitted(
    TripLinkSubmitted event,
    Emitter<TripsState> emit,
  ) async {
    final res = await linkNewBooking(
      airline: event.airline,
      bookingRef: event.bookingRef,
      passengerName: event.passengerName,
    );
    await res.fold(
      (f) async => emit(state.copyWith(errorMessage: f.message)),
      (newTrip) async {
        final allRes = await getAllTrips();
        allRes.fold(
          (_) => emit(state.copyWith(lastLinkedTrip: newTrip)),
          (trips) => emit(
            state.copyWith(
              trips: trips,
              lastLinkedTrip: newTrip,
              selectedCategory: 'upcoming',
              ownershipFilter: 'All',
            ),
          ),
        );
      },
    );
  }

  void _onOfflineToggled(TripsOfflineToggled event, Emitter<TripsState> emit) {
    emit(state.copyWith(isOffline: event.isOffline));
  }
}
