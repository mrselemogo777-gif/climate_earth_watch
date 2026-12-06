import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/design/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('profile');
  await Hive.openBox('field_reports');
  runApp(const EarthWatchApp());
}

class EarthWatchApp extends StatelessWidget {
  const EarthWatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Earth Watch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
