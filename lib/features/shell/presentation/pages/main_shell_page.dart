import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traveller_manager/core/widgets/aero_widgets.dart';
import 'package:traveller_manager/core/widgets/glass_bottom_nav.dart';
import 'package:traveller_manager/features/account/presentation/bloc/account_bloc.dart';
import 'package:traveller_manager/features/account/presentation/pages/account_pages.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:traveller_manager/features/services/presentation/bloc/services_bloc.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_event.dart';
import 'package:traveller_manager/features/trips/presentation/pages/trips_pages.dart';
import 'package:traveller_manager/features/updates/presentation/bloc/updates_bloc.dart';
import 'package:traveller_manager/features/updates/presentation/pages/updates_pages.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final userId = context.read<AuthBloc>().state.user?.id ?? 'user_mira';
    context.read<TripsBloc>().add(const TripsLoadRequested());
    context.read<ServicesBloc>().add(
      const ServicesLoadForTrip('trip_jy214_mira'),
    );
    context.read<UpdatesBloc>().add(const UpdatesLoadRequested());
    context.read<AccountBloc>().add(AccountLoadRequested(userId));
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<UpdatesBloc>().state.unreadCount;

    return AeroScaffold(
      bottomNavigationBar: GlassTabBar.minimizable(
        barHeight: 70,
        tabs: [
          const GlassTab(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const GlassTab(
            icon: Icon(Icons.luggage_outlined),
            activeIcon: Icon(Icons.luggage_rounded),
            label: 'Trips',
          ),
          const GlassTab(
            icon: Icon(Icons.notifications_none_outlined),
            activeIcon: Icon(Icons.notifications_none_rounded),
            label: 'Updates',
          ),
          const GlassTab(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Account',
          ),
        ],
        selectedIndex: _currentIndex,
        onTabSelected: (value) => value != _currentIndex
            ? setState(() => _currentIndex = value)
            : null,
        // trailingButton: GlassTabBarTrailingButton(
        //   icon: const Icon(Icons.settings),
        //   label: 'Settings',
        //   onTap: () {},
        // ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(onOpenTripsTab: () => setState(() => _currentIndex = 1)),
          const TripsPage(),
          const UpdatesPage(),
          const AccountPage(),
        ],
      ),
    );
  }
}
