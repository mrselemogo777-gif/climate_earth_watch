import 'package:flutter/material.dart';
import 'core/design/theme/app_theme.dart';

void main() {
  runApp(const EarthWatchApp());
}

class EarthWatchApp extends StatelessWidget {
  const EarthWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Earth Watch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: Center(
          child: Text(
            'Earth Watch\nDesign System Loaded',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
