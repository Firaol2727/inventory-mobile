import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/widgets/active_shop_bar.dart';

AppState _state({required List<Map<String, dynamic>> shops}) =>
    AppState(ApiClient(baseUrl: 'http://localhost'), TokenStore())
      ..shops = shops;

Future<void> _pump(WidgetTester tester, AppState state) => tester.pumpWidget(
  MaterialApp(
    localizationsDelegates: KooLocalizations.delegates,
    supportedLocales: KooLocalizations.supportedLocales,
    home: Scaffold(body: ActiveShopBar(state: state)),
  ),
);

void main() {
  testWidgets('shows the current shop and offers to switch', (tester) async {
    await _pump(
      tester,
      _state(
        shops: [
          {
            'id': 'a',
            'name': 'Piassa store',
            'current': false,
            'subscription': {'status': 'trialing'},
          },
          {
            'id': 'b',
            'name': 'Bole branch',
            'current': true,
            'subscription': {'status': 'active'},
          },
        ],
      ),
    );

    expect(find.text('Active shop'), findsOneWidget);
    expect(find.text('Bole branch'), findsOneWidget);
    expect(find.text('Piassa store'), findsNothing);
    expect(find.text('Switch'), findsOneWidget);
    expect(find.text('No active plan'), findsNothing);
  });

  testWidgets('warns when the active shop has no plan', (tester) async {
    await _pump(
      tester,
      _state(
        shops: [
          {
            'id': 'c',
            'name': 'New shop',
            'current': true,
            'subscription': {'status': 'expired'},
          },
        ],
      ),
    );

    expect(find.text('New shop'), findsOneWidget);
    expect(find.text('No active plan'), findsOneWidget);
    expect(find.text('Shops'), findsOneWidget);
  });
}
