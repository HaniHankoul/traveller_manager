import 'package:traveller_manager/core/database/app_database.dart';
import 'package:traveller_manager/features/account/data/datasources/account_local_datasource.dart';
import 'package:traveller_manager/features/account/data/repositories/account_repository_impl.dart';
import 'package:traveller_manager/features/account/domain/repositories/account_repository.dart';
import 'package:traveller_manager/features/account/domain/usecases/account_usecases.dart';
import 'package:traveller_manager/features/account/presentation/bloc/account_bloc.dart';
import 'package:traveller_manager/features/assistance/data/datasources/assistance_local_datasource.dart';
import 'package:traveller_manager/features/assistance/data/repositories/assistance_repository_impl.dart';
import 'package:traveller_manager/features/assistance/domain/repositories/assistance_repository.dart';
import 'package:traveller_manager/features/assistance/domain/usecases/assistance_usecases.dart';
import 'package:traveller_manager/features/assistance/presentation/bloc/assistance_bloc.dart';
import 'package:traveller_manager/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:traveller_manager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:traveller_manager/features/auth/domain/repositories/auth_repository.dart';
import 'package:traveller_manager/features/auth/domain/usecases/auth_usecases.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:traveller_manager/features/services/data/datasources/services_local_datasource.dart';
import 'package:traveller_manager/features/services/data/repositories/services_repository_impl.dart';
import 'package:traveller_manager/features/services/domain/repositories/services_repository.dart';
import 'package:traveller_manager/features/services/domain/usecases/services_usecases.dart';
import 'package:traveller_manager/features/services/presentation/bloc/services_bloc.dart';
import 'package:traveller_manager/features/trips/data/datasources/trips_local_datasource.dart';
import 'package:traveller_manager/features/trips/data/repositories/trips_repository_impl.dart';
import 'package:traveller_manager/features/trips/domain/repositories/trips_repository.dart';
import 'package:traveller_manager/features/trips/domain/usecases/trips_usecases.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:traveller_manager/features/updates/data/datasources/updates_local_datasource.dart';
import 'package:traveller_manager/features/updates/data/repositories/updates_repository_impl.dart';
import 'package:traveller_manager/features/updates/domain/repositories/updates_repository.dart';
import 'package:traveller_manager/features/updates/domain/usecases/updates_usecases.dart';
import 'package:traveller_manager/features/updates/presentation/bloc/updates_bloc.dart';

/// Clean Architecture dependency container (zero external DI package required).
///
/// To integrate a backend REST/GraphQL API later:
/// 1. Add `<Feature>RemoteDataSource` alongside each `<Feature>LocalDataSource`.
/// 2. Inject both into `<Feature>RepositoryImpl` here without changing domain or UI layers.
class InjectionContainer {
  InjectionContainer._();

  static late final AppDatabase database;

  // DataSources
  static late final AuthLocalDataSource authLocalDataSource;
  static late final TripsLocalDataSource tripsLocalDataSource;
  static late final ServicesLocalDataSource servicesLocalDataSource;
  static late final AssistanceLocalDataSource assistanceLocalDataSource;
  static late final UpdatesLocalDataSource updatesLocalDataSource;
  static late final AccountLocalDataSource accountLocalDataSource;

  // Repositories
  static late final AuthRepository authRepository;
  static late final TripsRepository tripsRepository;
  static late final ServicesRepository servicesRepository;
  static late final AssistanceRepository assistanceRepository;
  static late final UpdatesRepository updatesRepository;
  static late final AccountRepository accountRepository;

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    database = AppDatabase.instance;
    await database.database; // Ensure SQLite schema & seed data are ready

    // DataSources
    authLocalDataSource = AuthLocalDataSourceImpl(database);
    tripsLocalDataSource = TripsLocalDataSourceImpl(database);
    servicesLocalDataSource = ServicesLocalDataSourceImpl(database);
    assistanceLocalDataSource = AssistanceLocalDataSourceImpl(database);
    updatesLocalDataSource = UpdatesLocalDataSourceImpl(database);
    accountLocalDataSource = AccountLocalDataSourceImpl(database);

    // Repositories
    authRepository = AuthRepositoryImpl(authLocalDataSource);
    tripsRepository = TripsRepositoryImpl(tripsLocalDataSource);
    servicesRepository = ServicesRepositoryImpl(servicesLocalDataSource);
    assistanceRepository = AssistanceRepositoryImpl(assistanceLocalDataSource);
    updatesRepository = UpdatesRepositoryImpl(updatesLocalDataSource);
    accountRepository = AccountRepositoryImpl(accountLocalDataSource);

    _initialized = true;
  }

  // BLoC Factories
  static AuthBloc createAuthBloc() => AuthBloc(
        getSignedInUser: GetSignedInUserUseCase(authRepository),
        signInUseCase: SignInUseCase(authRepository),
        signUpUseCase: SignUpUseCase(authRepository),
        resetPasswordUseCase: ResetPasswordUseCase(authRepository),
        signOutUseCase: SignOutUseCase(authRepository),
      );

  static TripsBloc createTripsBloc() => TripsBloc(
        getAllTrips: GetAllTripsUseCase(tripsRepository),
        getTripDetail: GetTripDetailUseCase(tripsRepository),
        linkNewBooking: LinkNewBookingUseCase(tripsRepository),
        refreshFlightStatus: RefreshFlightStatusUseCase(tripsRepository),
      );

  static ServicesBloc createServicesBloc() => ServicesBloc(
        getServicesForTrip: GetServicesForTripUseCase(servicesRepository),
        linkService: LinkServiceUseCase(servicesRepository),
        submitTransferChange: SubmitTransferChangeUseCase(servicesRepository),
      );

  static AssistanceBloc createAssistanceBloc() => AssistanceBloc(
        getCasesForTrip: GetCasesForTripUseCase(assistanceRepository),
        getRequestsForCase: GetRequestsForCaseUseCase(assistanceRepository),
        updatePartnerRequestStatus: UpdatePartnerRequestStatusUseCase(assistanceRepository),
      );

  static UpdatesBloc createUpdatesBloc() => UpdatesBloc(
        getUpdates: GetUpdatesUseCase(updatesRepository),
        markUpdateRead: MarkUpdateReadUseCase(updatesRepository),
      );

  static AccountBloc createAccountBloc() => AccountBloc(
        updateContactEmail: UpdateContactEmailUseCase(accountRepository),
        changePassword: ChangePasswordUseCase(accountRepository),
        getNotificationPrefs: GetNotificationPrefsUseCase(accountRepository),
        updateNotificationPrefs: UpdateNotificationPrefsUseCase(accountRepository),
        getBookingAccessList: GetBookingAccessListUseCase(accountRepository),
        grantBookingAccess: GrantBookingAccessUseCase(accountRepository),
        revokeBookingAccess: RevokeBookingAccessUseCase(accountRepository),
      );
}
