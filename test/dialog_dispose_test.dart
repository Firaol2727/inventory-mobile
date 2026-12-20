// Closing a dialog must not draw its text fields with a controller that has
// already been disposed. That raised a red error screen for a moment after
// "Create shop": the dialog is still sliding away when its future completes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/more_screen.dart';
import 'package:koo/screens/shops_screen.dart';

class _Api extends ApiClient {
  _Api() : super(baseUrl: 'http://localhost');
  final List<(String, Map)> posts = [];

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async =>
      <dynamic>[];

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    posts.add((path, Map.of(body as Map)));
    // Creating is not what is under test; an error answer keeps it simple.
    throw const ApiException('Not needed for this test');
  }
}

AppState _owner(_Api api) =>
    AppState(api, TokenStore())
      ..role = 'OWNER'
      ..ownedShopCount = 1
      ..maxOwnedShops = 3
      ..shops = [
        {'id': 's1', 'name': 'First', 'current': true},
      ];

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      builder: (context, child) {
        KooLocalizations.track(context);
        return child!;
      },
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

/// Draws the frames of a dialog closing one at a time, since the fault only
/// showed while it was still animating out.
Future<void> _pumpThroughClose(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.pumpAndSettle();
}

void main() {
  group('add a shop', () {
    testWidgets('creating closes the dialog without an error', (tester) async {
      final api = _Api();
      await _pump(tester, ShopsScreen(state: _owner(api)));
      await tester.tap(find.text('Add shop'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '  Bole branch ');
      await tester.tap(find.text('Create shop'));
      await _pumpThroughClose(tester);
      expect(tester.takeException(), isNull);
      // The trimmed name was handed back and sent.
      expect(api.posts.single.$1, '/shops');
      expect(api.posts.single.$2['name'], 'Bole branch');
    });

    testWidgets('cancelling closes it without an error', (tester) async {
      final api = _Api();
      await _pump(tester, ShopsScreen(state: _owner(api)));
      await tester.tap(find.text('Add shop'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Never created');
      await tester.tap(find.text('Cancel'));
      await _pumpThroughClose(tester);
      expect(tester.takeException(), isNull);
      expect(api.posts, isEmpty);
    });

    testWidgets('an empty name asks for one and stays open', (tester) async {
      final api = _Api();
      await _pump(tester, ShopsScreen(state: _owner(api)));
      await tester.tap(find.text('Add shop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create shop'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a shop name'), findsOneWidget);
      expect(find.text('Create shop'), findsOneWidget);
      expect(api.posts, isEmpty);
    });

    testWidgets('can be opened and closed again and again', (tester) async {
      final api = _Api();
      await _pump(tester, ShopsScreen(state: _owner(api)));
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Add shop'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await _pumpThroughClose(tester);
        expect(tester.takeException(), isNull, reason: 'round ${i + 1}');
      }
    });
  });

  group('add sales staff', () {
    testWidgets('creating closes the dialog without an error', (tester) async {
      final api = _Api();
      await _pump(tester, SalesStaffManager(state: _owner(api)));
      await tester.tap(find.text('Add sales staff'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), ' Abebe ');
      await tester.enterText(fields.at(1), 'abebe@example.com');
      await tester.enterText(fields.at(2), 'a-long-password');
      await tester.tap(find.text('Create login'));
      await _pumpThroughClose(tester);
      expect(tester.takeException(), isNull);
      final (path, body) = api.posts.single;
      expect(path, '/auth/sales-users');
      expect(body['fullName'], 'Abebe');
      expect(body['identifier'], 'abebe@example.com');
      expect(body['password'], 'a-long-password');
    });

    testWidgets('cancelling closes it without an error', (tester) async {
      final api = _Api();
      await _pump(tester, SalesStaffManager(state: _owner(api)));
      await tester.tap(find.text('Add sales staff'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Someone');
      await tester.tap(find.text('Cancel'));
      await _pumpThroughClose(tester);
      expect(tester.takeException(), isNull);
      expect(api.posts, isEmpty);
    });
  });
}
