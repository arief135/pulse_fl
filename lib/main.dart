import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Lock to portrait — landscape adds no value here and complicates the
  // tap-to-scan ergonomic.
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp]).then((_) {
    runApp(const ProviderScope(child: PulseApp()));
  });
}

class PulseApp extends StatelessWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pulse',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark, // intentional — the brand is dark
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const HomeScreen(),
    );
  }
}
