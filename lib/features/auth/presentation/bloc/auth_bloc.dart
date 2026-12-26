import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/features/auth/domain/usecases/auth_usecases.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_event.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final GetSignedInUserUseCase getSignedInUser;
  final SignInUseCase signInUseCase;
  final SignUpUseCase signUpUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final SignOutUseCase signOutUseCase;

  AuthBloc({
    required this.getSignedInUser,
    required this.signInUseCase,
    required this.signUpUseCase,
    required this.resetPasswordUseCase,
    required this.signOutUseCase,
  }) : super(const AuthState()) {
    on<AuthCheckSessionRequested>(_onCheckSession);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthResetPasswordRequested>(_onResetPassword);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthUserUpdated>(_onUserUpdated);
  }

  Future<void> _onCheckSession(
    AuthCheckSessionRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final res = await getSignedInUser();
    res.fold(
      (f) => emit(state.copyWith(status: AuthStatus.unauthenticated, errorMessage: f.message)),
      (user) {
        if (user != null) {
          emit(state.copyWith(status: AuthStatus.authenticated, user: user));
        } else {
          emit(state.copyWith(status: AuthStatus.unauthenticated, clearUser: true));
        }
      },
    );
  }

  Future<void> _onSignIn(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final res = await signInUseCase(email: event.email, password: event.password);
    res.fold(
      (f) => emit(state.copyWith(status: AuthStatus.error, errorMessage: f.message)),
      (user) => emit(state.copyWith(status: AuthStatus.authenticated, user: user)),
    );
  }

  Future<void> _onSignUp(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final res = await signUpUseCase(
      fullName: event.fullName,
      email: event.email,
      password: event.password,
    );
    res.fold(
      (f) => emit(state.copyWith(status: AuthStatus.error, errorMessage: f.message)),
      (user) => emit(state.copyWith(status: AuthStatus.authenticated, user: user)),
    );
  }

  Future<void> _onResetPassword(
    AuthResetPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    final res = await resetPasswordUseCase(
      email: event.email,
      newPassword: event.newPassword,
    );
    res.fold(
      (f) => emit(state.copyWith(status: AuthStatus.error, errorMessage: f.message)),
      (_) => emit(state.copyWith(status: AuthStatus.passwordResetDone)),
    );
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await signOutUseCase();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void _onUserUpdated(AuthUserUpdated event, Emitter<AuthState> emit) {
    if (state.user != null) {
      emit(state.copyWith(user: state.user!.copyWith(contactEmail: event.contactEmail)));
    }
  }
}
