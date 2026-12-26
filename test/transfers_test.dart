import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/transfers_screen.dart';

class _TransfersFakeApi extends ApiClient {
  _TransfersFakeApi() : super(baseUrl: 'http://localhost');

  final List<Map<String, dynamic>> postedTransfers = [];
  final List<Map<String, dynamic>> transfers = [
    {
      'id': 'trf-1',
      'referenceNumber': 'TRF-100',
      'direction': 'OUT',
      'fromShop': {'id': 'shop-1', 'name': 'Piassa'},
      'toShop': {'id': 'shop-2', 'name': 'Bole'},
      'transferredBy': 'Abebe',
      'notes': 'Branch restock',
      'createdAt': DateTime.now().toIso8601String(),
      'items': [
        {'productName': 'Sugar 1kg', 'sku': 'SUG-1', 'quantity': 3},
      ],
    },
  ];

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    return switch (path) {
      '/transfers' => List<dynamic>.from(transfers),
      '/shops/me/subscription' => {'status': 'active'},
      '/shops/mine' => {
        'shops': [
          {'id': 'shop-1', 'name': 'Piassa', 'role': 'OWNER', 'current': true},
          {'id': 'shop-2', 'name': 'Bole', 'role': 'OWNER', 'current': false},
        ],
        'maxOwnedShops': 3,
        'ownedCount': 2,
      },
      _ => <dynamic>[],
    };
  }

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    if (path == '/transfers') {
      postedTransfers.add(Map<String, dynamic>.from(body as Map));
      return {'id': 'trf-2'};
    }
    return <String, dynamic>{};
  }
}

void main() {
  testWidgets('lists transfers and submits a new transfer to another owned shop', (
    tester,
  ) async {
    final api = _TransfersFakeApi();
    final state = AppState(api, TokenStore())
      ..role = 'OWNER'
      ..shops = [
        {'id': 'shop-1', 'name': 'Piassa', 'role': 'OWNER', 'current': true},
        {'id': 'shop-2', 'name': 'Bole', 'role': 'OWNER', 'current': false},
      ]
      ..products = [
        {'id': 'p-1', 'name': 'Sugar 1kg', 'sku': 'SUG-1', 'quantity': 10},
      ];

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: TransfersScreen(state: state),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sent to Bole'), findsOneWidget);
    expect(find.text('Sugar 1kg (SUG-1)'), findsOneWidget);

    await tester.tap(find.text('New transfer'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_circle_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Transfer 1 unit'));
    await tester.pumpAndSettle();

    expect(api.postedTransfers, [
      {
        'toShopId': 'shop-2',
        'items': [
          {'productId': 'p-1', 'quantity': 1},
        ],
      },
    ]);
  });
}
