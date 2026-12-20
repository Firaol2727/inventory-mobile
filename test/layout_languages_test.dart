// Opens each main screen at a small phone size in every language and fails on
// layout overflow, since Amharic and Afaan Oromo text is often longer than English.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/main.dart';
import 'package:koo/screens/auth_screen.dart';
import 'package:koo/screens/contact_screen.dart';
import 'package:koo/screens/forgot_password_screen.dart';
import 'package:koo/screens/shops_screen.dart';
import 'package:koo/screens/staff_performance_screen.dart';
import 'package:koo/screens/subscription_screen.dart';

final _today = DateTime.now().toIso8601String();

final _products = [
  {
    'id': 'p1',
    'name': 'Water 1L',
    'sku': 'W-1',
    'quantity': 3,
    'reorderLevel': 5,
    'sellingPrice': '10.00',
    'costPrice': '4.00',
    'category': {'id': 'c1', 'name': 'Drinks'},
  },
  {
    'id': 'p2',
    'name': 'Bread',
    'sku': 'B-2',
    'quantity': 40,
    'reorderLevel': 5,
    'sellingPrice': '15.00',
    'costPrice': '9.00',
  },
];

final _sales = [
  {
    'id': 's1',
    'receiptNumber': 'R-0001',
    'status': 'COMPLETED',
    'paymentMethod': 'CASH',
    'total': '35.00',
    'createdAt': _today,
    'user': {'fullName': 'Sara'},
    'items': [
      {
        'quantity': 2,
        'unitPrice': '10.00',
        'product': {'name': 'Water 1L'},
      },
    ],
  },
];

final _subscription = <String, dynamic>{
  'status': 'trialing',
  'daysRemaining': 9,
  'shop': {'id': 'shop1', 'name': 'Piassa store'},
  'plans': [],
};

class _FakeApi extends ApiClient {
  _FakeApi() : super(baseUrl: 'http://localhost');

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    if (path == '/shops/me/subscription') return _subscription;
    if (path == '/shops/mine') {
      return {'shops': [], 'ownedCount': 1, 'maxOwnedShops': 3};
    }
    if (path == '/reports/staff') {
      return {
        'totals': {'revenue': 35, 'profit': 15, 'transactions': 1},
        'people': [
          {
            'userId': 'u1',
            'name': 'Sara',
            'role': 'SALES',
            'transactions': 1,
            'units': 2,
            'revenue': 35,
            'cost': 20,
            'profit': 15,
          },
        ],
      };
    }
    if (path.startsWith('/reports')) return <String, dynamic>{};
    if (path == '/products') return _products;
    if (path == '/sales') return _sales;
    return <dynamic>[];
  }
}

AppState _state(String role) {
  final api = _FakeApi()..token = 'token';
  return AppState(api, TokenStore())
    ..role = role
    ..ready = true
    ..email = 'owner@example.com'
    ..phone = '+251911223344'
    ..ownedShopCount = role == 'OWNER' ? 1 : 0
    ..products = _products
    ..sales = _sales
    ..subscription = _subscription
    ..dashboard = {
      'todayRevenue': 35,
      'todayProfit': 15,
      'lowStockCount': 1,
      'productCount': 2,
    }
    ..shops = [
      {
        'id': 'shop1',
        'name': 'Piassa store',
        'role': role,
        'current': true,
        'subscription': {'status': 'trialing'},
      },
    ];
}

Future<void> _show(
  WidgetTester tester,
  String code,
  Widget page, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(code),
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      builder: (context, child) {
        KooLocalizations.track(context);
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: page,
    ),
  );
  await tester.pumpAndSettle();
}

void _noOverflow(WidgetTester tester, String where) {
  final error = tester.takeException();
  expect(error, isNull, reason: '$where: $error');
}

void main() {
  // People raise the system text size for readability; every tab must still
  // fit (no clipped labels or overflow) at 1.5x and 2x.
  group('large text', () {
    setUp(() {
      final view =
          TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(360, 780);
      view.devicePixelRatio = 1;
    });
    tearDown(() {
      final view =
          TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });

    for (final scale in [1.5, 2.0]) {
      for (final role in ['OWNER', 'SALES']) {
        testWidgets('$role tabs at ${scale}x text', (tester) async {
          final state = _state(role);
          await _show(tester, 'en', HomeShell(state: state), textScale: scale);
          final tabs = role == 'OWNER' ? 5 : 4;
          for (var i = 0; i < tabs; i++) {
            state.setTab(i);
            await tester.pumpAndSettle();
            _noOverflow(tester, '$role tab $i at ${scale}x');
          }
        });
      }
    }
  });

  for (final code in ['en', 'am', 'om']) {
    group('[$code]', () {
      setUp(() {
        final view =
            TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
        view.physicalSize = const Size(360, 780);
        view.devicePixelRatio = 1;
      });
      tearDown(() {
        final view =
            TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
        view.resetPhysicalSize();
        view.resetDevicePixelRatio();
      });

      for (final role in ['OWNER', 'SALES']) {
        testWidgets('$role tabs', (tester) async {
          final state = _state(role);
          await _show(tester, code, HomeShell(state: state));
          final tabs = role == 'OWNER' ? 5 : 4;
          for (var i = 0; i < tabs; i++) {
            state.setTab(i);
            await tester.pumpAndSettle();
            _noOverflow(tester, '$role tab $i');
          }
        });
      }

      testWidgets('sign in and sign up', (tester) async {
        final state = AppState(_FakeApi(), TokenStore());
        await _show(tester, code, AuthScreen(state: state));
        _noOverflow(tester, 'sign in');
        await tester.tap(find.byType(TextButton).last);
        await tester.pumpAndSettle();
        _noOverflow(tester, 'sign up');
      });

      testWidgets('other screens', (tester) async {
        final owner = _state('OWNER');
        final pages = <String, Widget>{
          'forgot password': ForgotPasswordScreen(state: owner),
          'sign-in details': ContactScreen(state: owner),
          'shops': ShopsScreen(state: owner),
          'subscription': SubscriptionScreen(state: owner),
          'staff performance': StaffPerformanceScreen(state: owner),
        };
        for (final entry in pages.entries) {
          await _show(tester, code, entry.value);
          _noOverflow(tester, entry.key);
        }
      });
    });
  }
}
