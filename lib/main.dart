import 'package:flutter/material.dart';
import 'package:traveller_manager/app.dart';
import 'package:traveller_manager/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await InjectionContainer.init();
  runApp(const AeroStayOpsApp());
}
