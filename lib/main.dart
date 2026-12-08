import 'package:flutter/material.dart';

import 'components/update_gate.dart';
import 'models/app_state.dart';
import 'navigation.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'version.dart';

export 'version.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = await StorageService().load();
  runApp(StanTimeApp(initialState: state));
}

class StanTimeApp extends StatelessWidget {
  final AppState initialState;

  const StanTimeApp({super.key, required this.initialState});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: HomeScreen(initialState: initialState),
      builder: (context, child) => UpdateGate(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
