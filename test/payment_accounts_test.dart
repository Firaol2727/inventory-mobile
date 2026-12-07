import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/platform_admin_screen.dart';
import 'package:koo/screens/subscription_screen.dart';

const _telebirr = {
  'method': 'telebirr',
  'label': 'Telebirr',
  'paymentChannel': 'mobile_money',
  'accountName': 'Koo Technologies',
  'accountNumber': '0911 223344',
};
const _cbe = {
  'method': 'cbe',
  'label': 'Commercial Bank of Ethiopia (CBE)',
  'paymentChannel': 'bank_transfer',
  'accountName': 'Koo Technologies',
  'accountNumber': '1000123456789',
};

class _FakeApi extends ApiClient {
  _FakeApi({this.accounts = const [_telebirr, _cbe]})
    : super(baseUrl: 'http://localhost');
  final List<Map<String, dynamic>> accounts;
  final List<(String, String, Object?)> writes = [];

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async =>
      switch (path) {
        '/shops/me/subscription' => {
          'status': 'trialing',
          'daysRemaining': 3,
          'shop': {'name': 'Piassa store'},
        },
        '/shops/plans' => [
          {
            'key': 'month_1',
            'durationMonths': 1,
            'price': '500.00',
            'currency': 'ETB',
          },
        ],
        '/shops/payment-accounts' => accounts,
        '/platform/subscription-plans' => <dynamic>[],
        '/platform/payment-accounts' => [
          {..._telebirr, 'active': true},
          {
            'method': 'cbe',
            'label': 'Commercial Bank of Ethiopia (CBE)',
            'paymentChannel': 'bank_transfer',
            'accountName': null,
            'accountNumber': null,
            'active': false,
          },
        ],
        _ => <dynamic>[],
      };

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    writes.add(('POST', path, body));
    return <String, dynamic>{};
  }

  @override
  Future<dynamic> put(String path, [Object? body]) async {
    writes.add(('PUT', path, body));
    return <String, dynamic>{};
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget Function(AppState state) screen,
  _FakeApi api, {
  String lang = 'en',
  Size size = const Size(400, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final state = AppState(api, TokenStore());
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      home: Scaffold(body: screen(state)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openPayDialog(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('I have paid'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('I have paid'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('owners see where to pay, with the account details', (
    tester,
  ) async {
    await _pump(
      tester,
      (state) => SubscriptionScreen(state: state),
      _FakeApi(),
    );
    expect(find.text('Where to pay'), findsOneWidget);
    expect(find.text('0911 223344'), findsOneWidget);
    expect(find.text('1000123456789'), findsOneWidget);
    expect(find.text('Koo Technologies'), findsNWidgets(2));
  });

  testWidgets('paying into Telebirr fills in the channel and provider', (
    tester,
  ) async {
    final api = _FakeApi();
    await _pump(tester, (state) => SubscriptionScreen(state: state), api);
    await _openPayDialog(tester);

    expect(find.text('Send ETB 500.00 to:'), findsOneWidget);
    // Telebirr is picked, so there's nothing to type about the provider.
    expect(find.text('Bank or provider name'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Payer name'),
      'Abebe Kebede',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Transaction number / reference'),
      'TB12345',
    );
    await tester.tap(find.text('Send for review'));
    await tester.pumpAndSettle();

    expect(api.writes.single.$2, '/shops/me/payment-requests');
    expect(api.writes.single.$3, {
      'planKey': 'month_1',
      'payerName': 'Abebe Kebede',
      'paymentChannel': 'mobile_money',
      'bankOrProvider': 'Telebirr',
      'transactionNumber': 'TB12345',
    });
  });

  testWidgets('choosing CBE or Other in the payment dialog', (tester) async {
    final api = _FakeApi();
    await _pump(tester, (state) => SubscriptionScreen(state: state), api);
    await _openPayDialog(tester);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Other'));
    await tester.pumpAndSettle();
    expect(find.text('Bank or provider name'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'CBE'));
    await tester.pumpAndSettle();
    expect(find.text('Bank or provider name'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Payer name'),
      'Abebe',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Transaction number / reference'),
      'FT2601',
    );
    await tester.tap(find.text('Send for review'));
    await tester.pumpAndSettle();
    final body = api.writes.single.$3 as Map;
    expect(body['paymentChannel'], 'bank_transfer');
    expect(body['bankOrProvider'], 'CBE');
  });

  testWidgets('without payment accounts the old form is shown', (tester) async {
    await _pump(
      tester,
      (state) => SubscriptionScreen(state: state),
      _FakeApi(accounts: const []),
    );
    expect(find.text('Where to pay'), findsNothing);
    await _openPayDialog(tester);
    expect(find.text('Bank or provider name'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('the platform admin sets up the CBE account', (tester) async {
    final api = _FakeApi();
    await _pump(tester, (state) => PlatformAdminScreen(state: state), api);
    expect(find.text('Payment accounts'), findsOneWidget);
    expect(find.text('Not set up yet'), findsOneWidget);

    await tester.tap(find.text('Not set up yet'));
    await tester.pumpAndSettle();
    expect(find.text('CBE account'), findsOneWidget);

    // Can't show it to owners without details.
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter the account name and number first.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('account-number')),
      '1000 1234 56789',
    );
    await tester.enterText(
      find.byKey(const ValueKey('account-name')),
      'Koo Technologies PLC',
    );
    await tester.tap(find.text('Save account'));
    await tester.pumpAndSettle();
    final (method, path, body) = api.writes.single;
    expect(method, 'PUT');
    expect(path, '/platform/payment-accounts/cbe');
    expect(body, {
      'accountNumber': '1000 1234 56789',
      'accountName': 'Koo Technologies PLC',
      'active': true,
    });
  });

  for (final lang in ['am', 'om']) {
    testWidgets('[$lang] payment screens fit on a 320px phone', (tester) async {
      await _pump(
        tester,
        (state) => SubscriptionScreen(state: state),
        _FakeApi(),
        lang: lang,
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull, reason: 'subscription screen');
      await tester.scrollUntilVisible(
        find.byType(OutlinedButton),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(OutlinedButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'payment dialog');
      expect(find.byType(ChoiceChip), findsNWidgets(3));

      await _pump(
        tester,
        (state) => PlatformAdminScreen(state: state),
        _FakeApi(),
        lang: lang,
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
