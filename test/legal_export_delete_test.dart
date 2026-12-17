import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/delete_account_screen.dart';
import 'package:koo/screens/export_screen.dart';
import 'package:koo/screens/legal_screen.dart';

class _MemoryTokens extends TokenStore {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
  @override
  Future<void> delete() async => token = null;
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Terms and privacy', () {
    testWidgets('every document exists in every app language', (tester) async {
      await tester.runAsync(() async {
        for (final document in LegalDocument.values) {
          for (final language in appLanguages.keys) {
            final text = await loadLegalText(
              document,
              language,
              // Own cache, so the screens below load in the test's clock.
              bundle: PlatformAssetBundle(),
            );
            expect(text, startsWith('# '), reason: '$document $language');
            expect(text, contains('0966 003 807'));
          }
        }
      });
    });

    test('Markdown subset becomes headings, bullets and paragraphs', () {
      final blocks = legalBlocks(
        '# Title\n\nIntro line\nsecond line\n\n## 1. Part\n\n- **Bold** item\n- Other',
      );
      expect(blocks, hasLength(5));
    });

    testWidgets('shows the Amharic text when the app is in Amharic', (
      tester,
    ) async {
      await _pump(tester, const LegalScreen(), locale: const Locale('am'));
      expect(find.text('የአጠቃቀም ውል'), findsOneWidget);
      expect(find.text('የKoo የአጠቃቀም ውል'), findsOneWidget);
      await tester.tap(find.text('የግላዊነት ፖሊሲ'));
      await tester.pumpAndSettle();
      expect(find.text('የKoo የግላዊነት ፖሊሲ'), findsOneWidget);
    });

    testWidgets('shows the Afaan Oromo text', (tester) async {
      await _pump(
        tester,
        const LegalScreen(initial: LegalDocument.privacy),
        locale: const Locale('om'),
      );
      expect(find.text('Imaammata Iccitii Koo'), findsOneWidget);
    });
  });

  group('Excel export', () {
    test('periods are at most 31 days and never end after today', () {
      final today = DateTime(2026, 12, 9);
      expect(exportDayCount(DateTime(2026, 12, 1), DateTime(2026, 12, 31)), 31);
      expect(
        exportLastDay(DateTime(2026, 11, 1), today),
        DateTime(2026, 12, 1),
      );
      expect(exportLastDay(DateTime(2026, 12, 1), today), today);
    });

    testWidgets('quick periods fill in the dates', (tester) async {
      final state = AppState(
        ApiClient(baseUrl: 'http://localhost'),
        _MemoryTokens(),
      );
      await _pump(
        tester,
        ExportScreen(state: state, today: DateTime(2026, 12, 9)),
      );
      expect(find.text('1 Dec 2026'), findsOneWidget);
      expect(find.text('9 Dec 2026'), findsOneWidget);
      expect(find.text('9 days'), findsOneWidget);

      await tester.tap(find.text('Last month'));
      await tester.pumpAndSettle();
      expect(find.text('1 Nov 2026'), findsOneWidget);
      expect(find.text('30 Nov 2026'), findsOneWidget);
      expect(find.text('30 days'), findsOneWidget);
    });
  });

  group('Delete account', () {
    AppState owner(String baseUrl) =>
        AppState(ApiClient(baseUrl: baseUrl)..token = 't', _MemoryTokens())
          ..role = 'OWNER'
          ..shops = [
            {'id': 's1', 'name': 'Piassa store', 'role': 'OWNER'},
            {'id': 's2', 'name': 'Bole kiosk', 'role': 'OWNER'},
            {'id': 's3', 'name': 'Friend shop', 'role': 'SALES'},
          ];

    testWidgets('lists the shops that will close and needs the tick box', (
      tester,
    ) async {
      await _pump(
        tester,
        DeleteAccountScreen(state: owner('http://localhost')),
      );
      expect(find.text('Piassa store'), findsOneWidget);
      expect(find.text('Bole kiosk'), findsOneWidget);
      expect(find.text('Friend shop'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('delete-account-password')),
        'secret-password',
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('delete-account-button')),
      );
      await tester.tap(find.byKey(const ValueKey('delete-account-button')));
      await tester.pumpAndSettle();
      expect(find.text('Tick the box to confirm'), findsOneWidget);
      expect(find.text('Delete your account?'), findsNothing);
    });
  });
}
