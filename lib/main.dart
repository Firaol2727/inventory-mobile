import 'dart:async';
import 'package:flutter/material.dart';
import 'core/api_client.dart';
import 'core/app_lock.dart';
import 'core/secure_store.dart';
import 'core/app_state.dart';
import 'core/offline_store.dart';
import 'core/push.dart';
import 'core/token_store.dart';
import 'l10n/l10n.dart';
import 'screens/auth_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/more_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/platform_admin_screen.dart';
import 'screens/welcome_screen.dart';
import 'widgets/common.dart';
import 'widgets/active_shop_bar.dart';
import 'widgets/offline_banner.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(
    ApiClient(),
    TokenStore(),
    appLock: AppLock(ChannelSecureStore()),
    settings: ChannelSecureStore(),
    offline: FileOfflineStore(),
    retryInterval: const Duration(seconds: 30),
    push: FirebasePushMessaging(),
  );
  runApp(InventoryApp(state: state));
  state.initialize().then((_) async {
    // Koo was opened by tapping a notification.
    final note = await state.push?.launchNote();
    if (note != null) await state.openNotification(note.data);
  });
}

class InventoryApp extends StatefulWidget {
  const InventoryApp({super.key, required this.state});
  final AppState state;

  @override
  State<InventoryApp> createState() => _InventoryAppState();
}

class _InventoryAppState extends State<InventoryApp>
    with WidgetsBindingObserver {
  AppState get state => widget.state;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  final List<StreamSubscription<PushNote>> _pushSubscriptions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final push = state.push;
    if (push != null) {
      _pushSubscriptions
        ..add(push.received.listen(_showNote))
        ..add(push.opened.listen((note) => state.openNotification(note.data)));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final subscription in _pushSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  /// The phone shows no notification while Koo is open, so show a banner.
  void _showNote(PushNote note) {
    if (!state.signedIn) return;
    unawaited(state.notificationReceived(note.data));
    final messenger = _messenger.currentState;
    final context = _messenger.currentContext;
    if (messenger == null || context == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 6),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((note.title ?? '').isNotEmpty)
                Text(
                  note.title!,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              if ((note.body ?? '').isNotEmpty) Text(note.body!),
            ],
          ),
          action: SnackBarAction(
            label: context.l10n.notificationView,
            onPressed: () => state.openNotification(note.data),
          ),
        ),
      );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) state.appResumed();
    final lock = state.appLock;
    if (lock == null) return;
    if (lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.hidden) {
      lock.appPaused();
    } else if (lifecycle == AppLifecycleState.resumed) {
      lock.appResumed();
    }
  }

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
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
    valueListenable: state.locale,
    builder: (context, locale, _) => _app(locale),
  );

  Widget _app(Locale? locale) => MaterialApp(
    onGenerateTitle: (context) => context.l10n.appTitle,
    scaffoldMessengerKey: _messenger,
    debugShowCheckedModeBanner: false,
    theme: _theme,
    locale: locale,
    supportedLocales: KooLocalizations.supportedLocales,
    localizationsDelegates: KooLocalizations.delegates,
    // The lock screen sits above the navigator so open screens keep their state.
    builder: (context, child) {
      KooLocalizations.track(context);
      return _lockLayer(child);
    },
    home: AnimatedBuilder(
      animation: state,
      builder: (context, _) => !state.ready
          ? const LoadingScreen()
          : !state.signedIn && !state.introSeen
          ? WelcomeScreen(state: state, onDone: state.markIntroSeen)
          : !state.signedIn
          ? AuthScreen(state: state)
          : HomeShell(state: state),
    ),
  );

  Widget _lockLayer(Widget? child) => ListenableBuilder(
    listenable: Listenable.merge([
      state,
      if (state.appLock != null) state.appLock!,
    ]),
    builder: (context, _) {
      final lock = state.appLock;
      final showLock =
          lock != null && lock.locked && state.ready && state.signedIn;
      return Stack(
        children: [
          ExcludeSemantics(excluding: showLock, child: child!),
          if (showLock)
            Positioned.fill(
              child: LockScreen(lock: lock, state: state),
            ),
        ],
      );
    },
  );
}

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    if (state.role == 'SUPERADMIN') {
      return Scaffold(
        body: SafeArea(child: PlatformAdminScreen(state: state)),
      );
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
            InventoryScreen(state: state),
            ReportsScreen(state: state),
            MoreScreen(state: state),
          ];
    final t = context.l10n;
    final destinations = isOwner
        ? [
            NavigationDestination(
              icon: const Icon(Icons.grid_view_rounded),
              label: t.tabOverview,
            ),
            NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              label: t.tabStock,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              label: t.tabSales,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_rounded),
              label: t.tabReports,
            ),
            NavigationDestination(
              icon: const Icon(Icons.more_horiz_rounded),
              label: t.tabMore,
            ),
          ]
        : [
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              label: t.tabSales,
            ),
            NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              label: t.tabStock,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_rounded),
              label: t.tabMySales,
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_circle_outlined),
              label: t.tabAccount,
            ),
          ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ActiveShopBar(state: state),
            OfflineBanner(
              state: state,
              onOpenSales: () => state.setTab(isOwner ? 2 : 0),
            ),
            Expanded(
              child: IndexedStack(index: state.selectedTab, children: pages),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.selectedTab,
        onDestinationSelected: state.setTab,
        destinations: destinations,
      ),
    );
  }
}
