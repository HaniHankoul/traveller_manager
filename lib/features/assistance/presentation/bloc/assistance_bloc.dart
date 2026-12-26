import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/features/assistance/domain/entities/assistance_entities.dart';
import 'package:traveller_manager/features/assistance/domain/usecases/assistance_usecases.dart';

abstract class AssistanceEvent extends Equatable {
  const AssistanceEvent();
  @override
  List<Object?> get props => [];
}

class AssistanceLoadForTrip extends AssistanceEvent {
  final String tripId;
  const AssistanceLoadForTrip(this.tripId);
  @override
  List<Object?> get props => [tripId];
}

class AssistanceLoadCaseRequests extends AssistanceEvent {
  final String caseId;
  const AssistanceLoadCaseRequests(this.caseId);
  @override
  List<Object?> get props => [caseId];
}

class AssistanceUpdateRequestStatus extends AssistanceEvent {
  final String requestId;
  final String caseId;
  final String status;
  const AssistanceUpdateRequestStatus({
    required this.requestId,
    required this.caseId,
    required this.status,
  });
  @override
  List<Object?> get props => [requestId, caseId, status];
}

class AssistanceState extends Equatable {
  final bool isLoading;
  final List<AssistanceCaseEntity> cases;
  final List<PartnerRequestEntity> requests;
  final String? errorMessage;

  const AssistanceState({
    this.isLoading = false,
    this.cases = const [],
    this.requests = const [],
    this.errorMessage,
  });

  AssistanceState copyWith({
    bool? isLoading,
    List<AssistanceCaseEntity>? cases,
    List<PartnerRequestEntity>? requests,
    String? errorMessage,
  }) {
    return AssistanceState(
      isLoading: isLoading ?? this.isLoading,
      cases: cases ?? this.cases,
      requests: requests ?? this.requests,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, cases, requests, errorMessage];
}

class AssistanceBloc extends Bloc<AssistanceEvent, AssistanceState> {
  final GetCasesForTripUseCase getCasesForTrip;
  final GetRequestsForCaseUseCase getRequestsForCase;
  final UpdatePartnerRequestStatusUseCase updatePartnerRequestStatus;

  AssistanceBloc({
    required this.getCasesForTrip,
    required this.getRequestsForCase,
    required this.updatePartnerRequestStatus,
  }) : super(const AssistanceState()) {
    on<AssistanceLoadForTrip>(_onLoadCases);
    on<AssistanceLoadCaseRequests>(_onLoadRequests);
    on<AssistanceUpdateRequestStatus>(_onUpdateStatus);
  }

  Future<void> _onLoadCases(
    AssistanceLoadForTrip event,
    Emitter<AssistanceState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final res = await getCasesForTrip(event.tripId);
    res.fold(
      (f) => emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      (cases) => emit(state.copyWith(isLoading: false, cases: cases)),
    );
  }

  Future<void> _onLoadRequests(
    AssistanceLoadCaseRequests event,
    Emitter<AssistanceState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final res = await getRequestsForCase(event.caseId);
    res.fold(
      (f) => emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      (requests) => emit(state.copyWith(isLoading: false, requests: requests)),
    );
  }

  Future<void> _onUpdateStatus(
    AssistanceUpdateRequestStatus event,
    Emitter<AssistanceState> emit,
  ) async {
    await updatePartnerRequestStatus(event.requestId, event.status);
    final res = await getRequestsForCase(event.caseId);
    res.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (requests) => emit(state.copyWith(requests: requests)),
    );
  }
}
