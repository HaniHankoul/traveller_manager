import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/features/services/domain/entities/service_entities.dart';
import 'package:traveller_manager/features/services/domain/usecases/services_usecases.dart';

abstract class ServicesEvent extends Equatable {
  const ServicesEvent();
  @override
  List<Object?> get props => [];
}

class ServicesLoadForTrip extends ServicesEvent {
  final String tripId;
  const ServicesLoadForTrip(this.tripId);
  @override
  List<Object?> get props => [tripId];
}

class ServiceLinkSubmitted extends ServicesEvent {
  final String tripId;
  final String serviceType;
  final String providerName;
  final String reservationRef;
  const ServiceLinkSubmitted({
    required this.tripId,
    required this.serviceType,
    required this.providerName,
    required this.reservationRef,
  });
  @override
  List<Object?> get props => [tripId, serviceType, providerName, reservationRef];
}

class TransferChangeSubmitted extends ServicesEvent {
  final String tripId;
  final String transferId;
  final String actionType;
  final String? requestedDate;
  final String? requestedTime;
  const TransferChangeSubmitted({
    required this.tripId,
    required this.transferId,
    required this.actionType,
    this.requestedDate,
    this.requestedTime,
  });
  @override
  List<Object?> get props => [tripId, transferId, actionType, requestedDate, requestedTime];
}

class ServicesState extends Equatable {
  final bool isLoading;
  final TripServicesBundle bundle;
  final LinkedServiceEntity? lastLinked;
  final bool changeSubmitted;
  final String? errorMessage;

  const ServicesState({
    this.isLoading = false,
    this.bundle = const TripServicesBundle(),
    this.lastLinked,
    this.changeSubmitted = false,
    this.errorMessage,
  });

  ServicesState copyWith({
    bool? isLoading,
    TripServicesBundle? bundle,
    LinkedServiceEntity? lastLinked,
    bool? changeSubmitted,
    String? errorMessage,
  }) {
    return ServicesState(
      isLoading: isLoading ?? this.isLoading,
      bundle: bundle ?? this.bundle,
      lastLinked: lastLinked ?? this.lastLinked,
      changeSubmitted: changeSubmitted ?? this.changeSubmitted,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, bundle, lastLinked, changeSubmitted, errorMessage];
}

class ServicesBloc extends Bloc<ServicesEvent, ServicesState> {
  final GetServicesForTripUseCase getServicesForTrip;
  final LinkServiceUseCase linkService;
  final SubmitTransferChangeUseCase submitTransferChange;

  ServicesBloc({
    required this.getServicesForTrip,
    required this.linkService,
    required this.submitTransferChange,
  }) : super(const ServicesState()) {
    on<ServicesLoadForTrip>(_onLoad);
    on<ServiceLinkSubmitted>(_onLinkService);
    on<TransferChangeSubmitted>(_onTransferChange);
  }

  Future<void> _onLoad(ServicesLoadForTrip event, Emitter<ServicesState> emit) async {
    emit(state.copyWith(isLoading: true, changeSubmitted: false));
    final res = await getServicesForTrip(event.tripId);
    res.fold(
      (f) => emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      (bundle) => emit(state.copyWith(isLoading: false, bundle: bundle)),
    );
  }

  Future<void> _onLinkService(
    ServiceLinkSubmitted event,
    Emitter<ServicesState> emit,
  ) async {
    final res = await linkService(
      tripId: event.tripId,
      serviceType: event.serviceType,
      providerName: event.providerName,
      reservationRef: event.reservationRef,
    );
    await res.fold(
      (f) async => emit(state.copyWith(errorMessage: f.message)),
      (created) async {
        final reloaded = await getServicesForTrip(event.tripId);
        reloaded.fold(
          (_) => emit(state.copyWith(lastLinked: created)),
          (bundle) => emit(state.copyWith(bundle: bundle, lastLinked: created)),
        );
      },
    );
  }

  Future<void> _onTransferChange(
    TransferChangeSubmitted event,
    Emitter<ServicesState> emit,
  ) async {
    final res = await submitTransferChange(
      tripId: event.tripId,
      transferId: event.transferId,
      actionType: event.actionType,
      requestedDate: event.requestedDate,
      requestedTime: event.requestedTime,
    );
    await res.fold(
      (f) async => emit(state.copyWith(errorMessage: f.message)),
      (_) async {
        final reloaded = await getServicesForTrip(event.tripId);
        reloaded.fold(
          (_) => emit(state.copyWith(changeSubmitted: true)),
          (bundle) => emit(state.copyWith(bundle: bundle, changeSubmitted: true)),
        );
      },
    );
  }
}
