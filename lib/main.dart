import 'package:flutter/material.dart';
import 'core/api_client.dart';
import 'core/app_state.dart';
import 'core/token_store.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/more_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/platform_admin_screen.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(ApiClient(), TokenStore());
  runApp(InventoryApp(state: state));
  state.initialize();
}

class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key, required this.state});
  final AppState state;

  static final ThemeData _theme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff177e73),
      brightness: Brightness.light,
      surface: const Color(0xfff7f8f7),
    ),
    scaffoldBackgroundColor: const Color(0xfff7f8f7),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xfff7f8f7),
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xfff3f5f4),
      hintStyle: const TextStyle(color: Color(0xff929b9a)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xff177e73), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xffdcefeb),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          fontSize: 11,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Stockroom',
    debugShowCheckedModeBanner: false,
    theme: _theme,
    home: AnimatedBuilder(
      animation: state,
      builder: (context, _) => !state.ready
          ? const LoadingScreen()
          : !state.signedIn
          ? AuthScreen(state: state)
          : HomeShell(state: state),
    ),
  );
}

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    if (state.role == 'SUPERADMIN') {
      return Scaffold(body: SafeArea(child: PlatformAdminScreen(state: state)));
    }
    final isOwner = state.isOwner;
    final pages = isOwner
        ? [
            DashboardScreen(state: state),
            InventoryScreen(state: state),
            SalesScreen(state: state),
            ReportsScreen(state: state),
            MoreScreen(state: state),
          ]
        : [
            SalesScreen(state: state),
            ReportsScreen(state: state),
            MoreScreen(state: state),
          ];
    final destinations = isOwner
        ? const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              label: 'Stock',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'Sales',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.more_horiz_rounded),
              label: 'More',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'Sales',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_rounded),
              label: 'Reports',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_circle_outlined),
              label: 'Account',
            ),
          ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: state.selectedTab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.selectedTab,
        onDestinationSelected: state.setTab,
        destinations: destinations,
      ),
    );
  }
}
