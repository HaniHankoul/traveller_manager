import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/features/account/domain/entities/account_entities.dart';
import 'package:traveller_manager/features/account/domain/usecases/account_usecases.dart';

abstract class AccountEvent extends Equatable {
  const AccountEvent();
  @override
  List<Object?> get props => [];
}

class AccountLoadRequested extends AccountEvent {
  final String userId;
  const AccountLoadRequested(this.userId);
  @override
  List<Object?> get props => [userId];
}

class AccountPrefsUpdated extends AccountEvent {
  final NotificationPrefsEntity prefs;
  const AccountPrefsUpdated(this.prefs);
  @override
  List<Object?> get props => [prefs];
}

class AccountContactEmailSaved extends AccountEvent {
  final String userId;
  final String contactEmail;
  const AccountContactEmailSaved({
    required this.userId,
    required this.contactEmail,
  });
  @override
  List<Object?> get props => [userId, contactEmail];
}

class AccountPasswordChanged extends AccountEvent {
  final String userId;
  final String currentPassword;
  final String newPassword;
  const AccountPasswordChanged({
    required this.userId,
    required this.currentPassword,
    required this.newPassword,
  });
  @override
  List<Object?> get props => [userId, currentPassword, newPassword];
}

class AccountGrantAccessSubmitted extends AccountEvent {
  final String tripId;
  final String flightNumber;
  final String recipientEmail;
  const AccountGrantAccessSubmitted({
    required this.tripId,
    required this.flightNumber,
    required this.recipientEmail,
  });
  @override
  List<Object?> get props => [tripId, flightNumber, recipientEmail];
}

class AccountRevokeAccessSubmitted extends AccountEvent {
  final String accessId;
  const AccountRevokeAccessSubmitted(this.accessId);
  @override
  List<Object?> get props => [accessId];
}

class AccountState extends Equatable {
  final bool isLoading;
  final NotificationPrefsEntity? prefs;
  final List<BookingAccessEntity> accessList;
  final String? feedbackMessage;
  final String? errorMessage;

  const AccountState({
    this.isLoading = false,
    this.prefs,
    this.accessList = const [],
    this.feedbackMessage,
    this.errorMessage,
  });

  List<BookingAccessEntity> get sharedByMe =>
      accessList.where((a) => a.direction == 'shared_by_me').toList();

  List<BookingAccessEntity> get managingForOthers =>
      accessList.where((a) => a.direction == 'managing_for_others').toList();

  AccountState copyWith({
    bool? isLoading,
    NotificationPrefsEntity? prefs,
    List<BookingAccessEntity>? accessList,
    String? feedbackMessage,
    String? errorMessage,
  }) {
    return AccountState(
      isLoading: isLoading ?? this.isLoading,
      prefs: prefs ?? this.prefs,
      accessList: accessList ?? this.accessList,
      feedbackMessage: feedbackMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    prefs,
    accessList,
    feedbackMessage,
    errorMessage,
  ];
}

class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final UpdateContactEmailUseCase updateContactEmail;
  final ChangePasswordUseCase changePassword;
  final GetNotificationPrefsUseCase getNotificationPrefs;
  final UpdateNotificationPrefsUseCase updateNotificationPrefs;
  final GetBookingAccessListUseCase getBookingAccessList;
  final GrantBookingAccessUseCase grantBookingAccess;
  final RevokeBookingAccessUseCase revokeBookingAccess;

  AccountBloc({
    required this.updateContactEmail,
    required this.changePassword,
    required this.getNotificationPrefs,
    required this.updateNotificationPrefs,
    required this.getBookingAccessList,
    required this.grantBookingAccess,
    required this.revokeBookingAccess,
  }) : super(const AccountState()) {
    on<AccountLoadRequested>(_onLoad);
    on<AccountPrefsUpdated>(_onPrefsUpdated);
    on<AccountContactEmailSaved>(_onContactSaved);
    on<AccountPasswordChanged>(_onPasswordChanged);
    on<AccountGrantAccessSubmitted>(_onGrantAccess);
    on<AccountRevokeAccessSubmitted>(_onRevokeAccess);
  }

  Future<void> _onLoad(
    AccountLoadRequested event,
    Emitter<AccountState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final prefsRes = await getNotificationPrefs(event.userId);
    final accessRes = await getBookingAccessList();
    NotificationPrefsEntity? prefs = state.prefs;
    List<BookingAccessEntity> accessList = state.accessList;

    prefsRes.fold((_) {}, (p) => prefs = p);
    accessRes.fold((_) {}, (a) => accessList = a);

    emit(
      state.copyWith(isLoading: false, prefs: prefs, accessList: accessList),
    );
  }

  Future<void> _onPrefsUpdated(
    AccountPrefsUpdated event,
    Emitter<AccountState> emit,
  ) async {
    final res = await updateNotificationPrefs(event.prefs);
    res.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (saved) => emit(state.copyWith(prefs: saved)),
    );
  }

  Future<void> _onContactSaved(
    AccountContactEmailSaved event,
    Emitter<AccountState> emit,
  ) async {
    final res = await updateContactEmail(event.userId, event.contactEmail);
    res.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (_) => emit(state.copyWith(feedbackMessage: 'Contact email saved.')),
    );
  }

  Future<void> _onPasswordChanged(
    AccountPasswordChanged event,
    Emitter<AccountState> emit,
  ) async {
    final res = await changePassword(
      userId: event.userId,
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
    );
    res.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (_) => emit(state.copyWith(feedbackMessage: 'Password updated.')),
    );
  }

  Future<void> _onGrantAccess(
    AccountGrantAccessSubmitted event,
    Emitter<AccountState> emit,
  ) async {
    final res = await grantBookingAccess(
      tripId: event.tripId,
      flightNumber: event.flightNumber,
      recipientEmail: event.recipientEmail,
    );
    await res.fold((f) async => emit(state.copyWith(errorMessage: f.message)), (
      _,
    ) async {
      final reloaded = await getBookingAccessList();
      reloaded.fold(
        (_) {},
        (list) => emit(
          state.copyWith(
            accessList: list,
            feedbackMessage: 'Access granted to ${event.recipientEmail}.',
          ),
        ),
      );
    });
  }

  Future<void> _onRevokeAccess(
    AccountRevokeAccessSubmitted event,
    Emitter<AccountState> emit,
  ) async {
    final res = await revokeBookingAccess(event.accessId);
    await res.fold((f) async => emit(state.copyWith(errorMessage: f.message)), (
      _,
    ) async {
      final reloaded = await getBookingAccessList();
      reloaded.fold(
        (_) {},
        (list) => emit(
          state.copyWith(
            accessList: list,
            feedbackMessage: 'Booking access revoked.',
          ),
        ),
      );
    });
  }
}
