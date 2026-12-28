import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traveller_manager/core/di/injection_container.dart';
import 'package:traveller_manager/core/theme/app_theme.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_event.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_state.dart';
import 'package:traveller_manager/features/auth/presentation/pages/auth_pages.dart';
import 'package:traveller_manager/features/shell/presentation/pages/main_shell_page.dart';

class AeroStayOpsApp extends StatelessWidget {
  const AeroStayOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              InjectionContainer.createAuthBloc()
                ..add(const AuthCheckSessionRequested()),
        ),
        BlocProvider(create: (_) => InjectionContainer.createTripsBloc()),
        BlocProvider(create: (_) => InjectionContainer.createServicesBloc()),
        BlocProvider(create: (_) => InjectionContainer.createAssistanceBloc()),
        BlocProvider(create: (_) => InjectionContainer.createUpdatesBloc()),
        BlocProvider(create: (_) => InjectionContainer.createAccountBloc()),
      ],
      child: MaterialApp(
        scrollBehavior: _GlassSafeScrollBehavior(),
        title: 'AeroLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state.status == AuthStatus.authenticated) {
              return const MainShellPage();
            }
            return const LaunchPage();
          },
        ),
      ),
    );
  }
}

class _GlassSafeScrollBehavior extends MaterialScrollBehavior {
  const _GlassSafeScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child; // Disables M3 stretch that breaks glass shaders
  }

  // Optional: uncomment for smooth iOS-style bounce without stretching
  // @override
  // ScrollPhysics getScrollPhysics(BuildContext context) =>
  //     const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}
