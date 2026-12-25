import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';

class AeroStayOpsApp extends StatelessWidget {
  const AeroStayOpsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [],
      child: MaterialApp(
        title: 'AeroStay Ops',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        // home: const MainShellPage(),
      ),
    );
  }
}
