import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/splash_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/forecast/presentation/forecast_screen.dart';
import '../../features/crops/presentation/crops_screen.dart';
import '../../features/livestock/presentation/livestock_screen.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (c, s) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (c, s) => const LoginScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (c, s) => const ProfileScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/live-monitor', builder: (c, s) => const LiveMonitorScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/crops', builder: (c, s) => const CropsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/livestock', builder: (c, s) => const LivestockScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/insights', builder: (c, s) => const InsightsScreen()),
        ]),
      ],
    ),
  ],
);

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B192C),
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0B192C),
          border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Professional Footer Strip
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              color: const Color(0xFF07111F), // Slightly darker than background
              child: const Text(
                '© 2027 BOTSWANA CLIMATE EARTH WATCH · ALL RIGHTS RESERVED',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            NavigationBar(
          backgroundColor: const Color(0xFF0B192C),
          surfaceTintColor: Colors.transparent,
          indicatorColor: const Color(0xFF38BDF8).withValues(alpha: 0.15),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (i) => navigationShell.goBranch(i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.satellite_alt_outlined, color: Colors.white54),
              selectedIcon: Icon(Icons.satellite_alt, color: Color(0xFF38BDF8)),
              label: 'Live Monitor',
            ),
            NavigationDestination(
              icon: Icon(Icons.agriculture_outlined, color: Colors.white54),
              selectedIcon: Icon(Icons.agriculture, color: Color(0xFF38BDF8)),
              label: 'Crop & Soil',
            ),
            NavigationDestination(
              icon: Icon(Icons.grass_outlined, color: Colors.white54),
              selectedIcon: Icon(Icons.grass, color: Color(0xFF38BDF8)),
              label: 'Rangeland',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined, color: Colors.white54),
              selectedIcon: Icon(Icons.insights, color: Color(0xFF38BDF8)),
              label: 'Insights',
            ),
          ],
          ),
        ],
      ),
    ),
  );
  }
}
