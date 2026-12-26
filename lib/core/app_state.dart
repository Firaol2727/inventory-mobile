import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale, WidgetsBinding;
import '../l10n/l10n.dart';
import 'api_client.dart';
import 'app_lock.dart';
import 'offline_store.dart';
import 'push.dart';
import 'secure_store.dart';
import 'tax_settings.dart';
import 'token_store.dart';

class AppState extends ChangeNotifier {
  AppState(
    this.api,
    this.tokenStore, {
    this.appLock,
    this.settings,
    this.offline,
    this.retryInterval,
    this.push,
  }) {
    api.onReachable = _onReachable;
  }
  final ApiClient api;
  final TokenStore tokenStore;

  /// Keeps the last loaded data and offline sales on this phone (null: memory only).
  final OfflineStore? offline;

  /// How often to try again while offline or while sales wait to sync
  /// (null: only when asked, e.g. on pull-to-refresh or when the app reopens).
  final Duration? retryInterval;

  /// Push notifications (null in tests): owners hear about their staff's sales.
  final PushMessaging? push;

  /// The address and language last given to the server for this phone.
  String? _deviceToken;
  String? _deviceLanguage;
  StreamSubscription<String>? _tokenRefreshes;

  /// Optional local PIN lock (null in tests).
  final AppLock? appLock;

  /// Saves this phone's choices, such as the language (null in tests).
  final SecureStore? settings;

  /// The language picked in Koo, or null to follow the phone's language.
  final ValueNotifier<Locale?> locale = ValueNotifier(null);
  static const _languageKey = 'language';

  /// Whether the welcome tour was already shown on this phone. Without a
  /// settings store (tests) it counts as seen.
  bool introSeen = true;
  static const _introKey = 'intro_seen';
  static const _taxKey = 'tax_settings';
  bool ready = false;
  bool busy = false;
  String? error;
  String? email;
  String? phone;

  /// How this account is shown (lock screen, account card): email, else phone.
  String? get accountLabel => email ?? phone;
  String role = 'OWNER';
  int selectedTab = 0;
  Map<String, dynamic> dashboard = {};
  Map<String, dynamic> subscription = {};

  /// Products with stock already reduced by sales still waiting to sync.
  List<dynamic> products = [];
  List<dynamic> categories = [];
  List<dynamic> purchases = [];
  List<dynamic> expenses = [];
  List<dynamic> requestedItems = [];

  /// The server's view of products and sales (offline sales not included).
  List<dynamic> _serverProducts = [];
  List<dynamic> _serverSales = [];

  /// Sales from the server, newest first, after the sales still on this phone.
  List<dynamic> get sales => [
    for (final entry in pendingSales.reversed) _pendingSaleCard(entry),
    ..._serverSales,
  ];

  /// Replaces the sales loaded from the server.
  set sales(List<dynamic> value) => _serverSales = List<dynamic>.of(value);

  /// True after a request failed because the server couldn't be reached.
  bool isOffline = false;

  /// When data was last loaded from the server (shown while offline).
  DateTime? lastSyncedAt;

  /// True while offline sales are being sent.
  bool syncing = false;

  /// Sales recorded without internet, for every shop of this account.
  final List<Map<String, dynamic>> _queue = [];
  Future<int>? _syncRun;
  Timer? _retryTimer;

  /// Offline sales of the current shop, oldest first. An entry with an
  /// 'error' was refused by the server and waits for the user.
  List<Map<String, dynamic>> get pendingSales => [
    for (final entry in _queue)
      if (entry['shopId'] == _shopId) entry,
  ];

  /// Offline sales that will be sent automatically.
  int get waitingSaleCount =>
      pendingSales.where((entry) => entry['error'] == null).length;

  /// Offline sales the server refused (for example: not enough stock).
  int get failedSaleCount =>
      pendingSales.where((entry) => entry['error'] != null).length;

  /// Every shop this account belongs to (from GET /shops/mine). The token is
  /// scoped to one of them at a time; switching issues a new token.
  List<dynamic> shops = [];
  int maxOwnedShops = 3;
  int ownedShopCount = 0;

  /// Product ids ranked by units sold in the last 90 days (best sellers first).
  List<String> topProductIds = [];

  bool get signedIn => api.token != null;
  bool get isOwner => role == 'OWNER';
  bool get canAddShop => ownedShopCount < maxOwnedShops;

  /// Only shop owners may open more shops; sales staff never can.
  bool get canCreateShops => isOwner && ownedShopCount > 0;
  int get pendingRequestCount => requestedItems
      .where((raw) => raw is Map && raw['status'] == 'PENDING')
      .length;
  List<Map<String, dynamic>> get transferTargetShops => [
    for (final raw in shops)
      if (raw is Map && raw['current'] != true && raw['role'] == 'OWNER')
        Map<String, dynamic>.from(raw),
  ];
  Map? get currentShop {
    for (final shop in shops) {
      if (shop is Map && shop['current'] == true) return shop;
    }
    return null;
  }

  Future<void> initialize() async {
    try {
      await appLock?.load();
      await _loadLanguage();
      await _loadIntroSeen();
      api.token = await tokenStore.read();
      if (api.token != null) {
        final claims = _claimsFromToken(api.token!);
        email = claims?['email'] as String?;
        phone = claims?['phone'] as String?;
        role = claims?['role'] as String? ?? 'OWNER';
        await _loadQueue();
        if (await _loadCache()) {
          // Show what was saved on this phone at once; update it in the background.
          ready = true;
          notifyListeners();
          unawaited(_refreshAtStart());
          return;
        }
        await _refreshAtStart();
      }
    } finally {
      ready = true;
      notifyListeners();
    }
  }

  Future<void> _refreshAtStart() async {
    try {
      await refresh();
    } on ApiException catch (exception) {
      if (exception.statusCode == 401) {
        await signOut();
      } else {
        error = exception.message;
        notifyListeners();
      }
    } catch (exception) {
      error = exception.toString();
      notifyListeners();
    }
  }

  /// Signs in or signs up. [identifier] is a phone number or an email.
  /// Signs in, or starts a sign-up. A sign-up creates nothing until the person presses Start in the
  /// Koo Telegram bot, so it returns the link to open instead of signing in. Returns that link for a
  /// sign-up, or null once signed in.
  Future<Uri?> authenticate({
    required String identifier,
    required String password,
    required bool register,
    String? fullName,
    String? shopName,
  }) async {
    Uri? signupLink;
    await _perform(() async {
      final response =
          await api.post(register ? '/auth/register' : '/auth/login', {
                'identifier': identifier.trim(),
                'password': password,
                if (register && (fullName ?? '').trim().isNotEmpty)
                  'fullName': fullName!.trim(),
                if (register && (shopName ?? '').trim().isNotEmpty)
                  'shopName': shopName!.trim(),
                // The sign-up form says that creating an account accepts
                // the Terms of Use and Privacy Policy.
                if (register) 'acceptTerms': true,
              })
              as Map;
      if (response['status'] == 'telegram_required') {
        final link = response['telegramLink'] as Map;
        signupLink = Uri.parse(link['url'] as String);
        return;
      }
      await _applySession(response);
    });
    return signupLink;
  }

  /// Switches the session to another shop the user belongs to.
  /// Call through [runAction] (e.g. performAction) so errors reach the UI.
  Future<void> switchShop(String shopId) async {
    // Send this shop's offline sales first; any left over wait for its next visit.
    await syncPendingSales();
    final response = await api.post('/shops/$shopId/switch') as Map;
    await _applySession(response);
  }

  /// Creates a new shop owned by this user and switches to it.
  Future<void> createShop(String name) async {
    // The offline queue belongs to the user, not the shop. Send this shop's
    // sales first, so they aren't tried against the new shop (which has no plan).
    await syncPendingSales();
    final response = await api.post('/shops', {'name': name.trim()}) as Map;
    await _applySession(response);
  }

  /// Adds or changes the phone number or email used to sign in. An empty
  /// value removes that one; the server keeps at least one.
  Future<void> updateContact({
    required String phone,
    required String email,
    required String currentPassword,
  }) async {
    final user =
        await api.patch('/auth/me/contact', {
              'phone': phone.trim(),
              'email': email.trim(),
              'currentPassword': currentPassword,
            })
            as Map;
    this.email = user['email'] as String?;
    this.phone = user['phone'] as String?;
    notifyListeners();
  }

  /// Deletes the owner's account and closes their shops on the server, then
  /// signs out here. Throws [ApiException] (e.g. wrong password) and keeps the
  /// session when the server refuses.
  Future<void> deleteAccount(String currentPassword) async {
    await api.post('/auth/me/delete', {'currentPassword': currentPassword});
    await signOut();
  }

  /// Excel file of the shop's sales and purchases from [from] to [to]
  /// (calendar days on this phone, at most 31 days). Owners only.
  /// Most rows one list screen asks for; the server allows up to 500.
  static const recordListLimit = 500;

  /// Purchases received from [from] to [to] (whole days, phone's time zone), newest first.
  Future<List<Map<String, dynamic>>> loadPurchases(
    DateTime from,
    DateTime to,
  ) => _loadRecords('/purchases', from, to);

  /// Expenses recorded from [from] to [to] (whole days, phone's time zone), newest first.
  Future<List<Map<String, dynamic>>> loadExpenses(DateTime from, DateTime to) =>
      _loadRecords('/expenses', from, to);

  Future<List<Map<String, dynamic>>> _loadRecords(
    String path,
    DateTime from,
    DateTime to,
  ) async {
    String day(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final rows = await api.get(
      path,
      query: {
        'from': day(from),
        'to': day(to),
        'offsetMinutes': '${DateTime.now().timeZoneOffset.inMinutes}',
        'limit': '$recordListLimit',
      },
    );
    return [
      for (final row in rows as List) Map<String, dynamic>.from(row as Map),
    ];
  }

  Future<List<int>> downloadSalesWorkbook(DateTime from, DateTime to) {
    String day(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return api.download(
      '/reports/export',
      query: {
        'from': day(from),
        'to': day(to),
        'offsetMinutes': '${DateTime.now().timeZoneOffset.inMinutes}',
        'lang': _notificationLanguage,
      },
    );
  }

  /// PDF of barcode labels (SKU barcode, name and optional selling price) for these products.
  Future<List<int>> downloadProductLabels(
    List<String> productIds, {
    bool includePrice = true,
  }) => api.postForDownload('/products/labels', {
    'ids': productIds,
    if (!includePrice) 'includePrice': false,
  });

  /// Records a customer request for an item that was not found in stock.
  Future<void> addRequestedItem({required String name, String? notes}) async {
    await api.post('/requested-items', {
      'name': name.trim(),
      if ((notes ?? '').trim().isNotEmpty) 'notes': notes!.trim(),
    });
    await refresh();
  }

  /// Increments how many times customers asked for a pending requested item.
  Future<void> incrementRequestedItem(String id) async {
    await api.post('/requested-items/$id/increment');
    await refresh();
  }

  /// Updates a requested item (name, notes, or owner status change).
  Future<void> updateRequestedItem(
    String id,
    Map<String, dynamic> body,
  ) async {
    await api.patch('/requested-items/$id', body);
    await refresh();
  }

  /// Deletes a requested item.
  Future<void> deleteRequestedItem(String id) async {
    await api.delete('/requested-items/$id');
    await refresh();
  }

  /// Lists stock transfers involving the active shop (owner only).
  Future<List<Map<String, dynamic>>> loadTransfers() async {
    final rows = await api.get('/transfers');
    return [
      for (final row in rows as List) Map<String, dynamic>.from(row as Map),
    ];
  }

  /// Transfers stock from the active shop to another shop owned by this user.
  Future<void> transferProducts({
    required String toShopId,
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    await api.post('/transfers', {
      'toShopId': toShopId,
      'items': items,
      if ((notes ?? '').trim().isNotEmpty) 'notes': notes!.trim(),
    });
    await refresh();
  }

  Future<void> _applySession(Map response) async {
    api.token = response['accessToken'] as String;
    final user = response['user'] as Map?;
    if (user != null) {
      email = user['email'] as String?;
      phone = user['phone'] as String?;
    }
    role = user?['role'] as String? ?? 'OWNER';
    selectedTab = 0;
    await tokenStore.write(api.token!);
    await _loadQueue();
    await refresh();
  }

  void _applyTopProducts(dynamic result) {
    topProductIds = [
      for (final row in result as List) '${(row as Map)['productId']}',
    ];
  }

  void _applyShops(dynamic result) {
    final data = Map<String, dynamic>.from(result as Map);
    shops = List<dynamic>.from(data['shops'] as List? ?? []);
    maxOwnedShops = (data['maxOwnedShops'] as num?)?.toInt() ?? 3;
    ownedShopCount = (data['ownedCount'] as num?)?.toInt() ?? 0;
  }

  Future<void> _loadIntroSeen() async {
    if (settings == null) return;
    try {
      introSeen = await settings!.read(_introKey) == 'yes';
    } catch (_) {
      introSeen = true; // never block the app on a storage error
    }
  }

  /// Called when the welcome tour is finished or skipped.
  Future<void> markIntroSeen() async {
    introSeen = true;
    notifyListeners();
    try {
      await settings?.write(_introKey, 'yes');
    } catch (_) {}
  }

  final Map<String, TaxSettings> _taxByShop = {};
  bool _taxLoaded = false;

  /// Tax settings are kept per shop, because an owner may have several.
  String get _taxShopKey => '${currentShop?['id'] ?? 'shop'}';

  /// The current shop's "tax on sales" setting; off until an owner sets it up.
  /// Kept on this phone, like the language.
  Future<TaxSettings> loadTaxSettings() async {
    if (!_taxLoaded) {
      _taxLoaded = true;
      try {
        final raw = await settings?.read(_taxKey);
        if (raw != null && raw.isNotEmpty) {
          for (final entry in (jsonDecode(raw) as Map).entries) {
            _taxByShop['${entry.key}'] = TaxSettings.fromJson(
              Map<String, dynamic>.from(entry.value as Map),
            );
          }
        }
      } catch (_) {
        // Treat a damaged value as "not set up".
      }
    }
    return _taxByShop[_taxShopKey] ?? TaxSettings.none;
  }

  Future<void> saveTaxSettings(TaxSettings value) async {
    _taxByShop[_taxShopKey] = value;
    try {
      await settings?.write(
        _taxKey,
        jsonEncode({
          for (final entry in _taxByShop.entries)
            entry.key: entry.value.toJson(),
        }),
      );
    } catch (_) {
      // Still applies for this session.
    }
  }

  Future<void> _loadLanguage() async {
    try {
      final code = await settings?.read(_languageKey);
      if (code != null && code.isNotEmpty) locale.value = Locale(code);
    } catch (_) {
      // Fall back to the phone's language.
    }
  }

  /// Shows Koo in [code] ('en', 'am', 'om'), or the phone's language when null.
  /// The choice stays on this phone, also after signing out.
  Future<void> setLanguage(String? code) async {
    locale.value = code == null ? null : Locale(code);
    try {
      if (code == null) {
        await settings?.delete(_languageKey);
      } else {
        await settings?.write(_languageKey, code);
      }
    } catch (_) {
      // Still applies for this session.
    }
    // Notifications are written in the app's language.
    unawaited(registerDevice());
  }

  Future<void> signOut() async {
    // Stop this phone's notifications for the account first (needs the token).
    await _unregisterDevice();
    // The PIN belongs to this sign-in; the next account starts without one.
    await appLock?.clear();
    _retryTimer?.cancel();
    _retryTimer = null;
    // Saved data goes; offline sales stay on the phone and are sent the next
    // time this account signs in.
    final user = _userId;
    if (user != null) await _storage((store) => store.delete(_cacheName(user)));
    _queue.clear();
    isOffline = false;
    lastSyncedAt = null;
    api.token = null;
    email = null;
    phone = null;
    role = 'OWNER';
    await tokenStore.delete();
    dashboard = {};
    subscription = {};
    products = [];
    _serverProducts = [];
    categories = [];
    _serverSales = [];
    purchases = [];
    expenses = [];
    requestedItems = [];
    shops = [];
    ownedShopCount = 0;
    topProductIds = [];
    selectedTab = 0;
    notifyListeners();
  }

  /// Sends offline sales, then loads everything again from the server.
  /// Without internet it keeps the saved data and marks the app offline.
  Future<void> refresh() async {
    if (role == 'SUPERADMIN') {
      dashboard = {};
      subscription = {};
      products = [];
      _serverProducts = [];
      categories = [];
      _serverSales = [];
      purchases = [];
      expenses = [];
      requestedItems = [];
      notifyListeners();
      return;
    }
    try {
      if (waitingSaleCount > 0) await syncPendingSales();
      await _fetchAll();
    } on ApiException catch (exception) {
      if (exception.network && lastSyncedAt != null) {
        isOffline = true;
        _updateRetryTimer();
        notifyListeners();
        return;
      }
      rethrow;
    }
    isOffline = false;
    lastSyncedAt = DateTime.now();
    _applyPendingStock();
    _updateRetryTimer();
    notifyListeners();
    await _saveCache();
    unawaited(registerDevice());
  }

  Future<void> _fetchAll() async {
    if (role == 'SALES') {
      final results = await Future.wait([
        api.get('/products'),
        api.get('/sales'),
        api.get('/categories'),
        api.get('/shops/me/subscription'),
        api.get('/shops/mine'),
        api.get('/sales/top-products'),
        api.get('/requested-items'),
      ]);
      _serverProducts = List<dynamic>.from(results[0] as List);
      _serverSales = List<dynamic>.from(results[1] as List);
      categories = List<dynamic>.from(results[2] as List);
      dashboard = {};
      subscription = Map<String, dynamic>.from(results[3] as Map);
      _applyShops(results[4]);
      _applyTopProducts(results[5]);
      requestedItems = List<dynamic>.from(results[6] as List);
      purchases = [];
      expenses = [];
      return;
    }
    final loadedCategories = await api.get('/categories');
    final results = await Future.wait([
      api.get('/reports/dashboard'),
      api.get('/products'),
      api.get('/sales'),
      api.get('/purchases'),
      api.get('/expenses'),
      api.get('/shops/me/subscription'),
      api.get('/shops/mine'),
      api.get('/sales/top-products'),
      api.get('/requested-items'),
    ]);
    categories = List<dynamic>.from(loadedCategories as List);
    dashboard = Map<String, dynamic>.from(results[0] as Map);
    _serverProducts = List<dynamic>.from(results[1] as List);
    _serverSales = List<dynamic>.from(results[2] as List);
    purchases = List<dynamic>.from(results[3] as List);
    expenses = List<dynamic>.from(results[4] as List);
    subscription = Map<String, dynamic>.from(results[5] as Map);
    _applyShops(results[6]);
    _applyTopProducts(results[7]);
    requestedItems = List<dynamic>.from(results[8] as List);
  }

  /// Tries the server now. Returns true when it was reached.
  Future<bool> checkConnection() async {
    try {
      await refresh();
    } catch (_) {
      // Errors other than "offline" show up where the data is used.
    }
    return !isOffline;
  }

  // ------------------------------------------------------------------ Sales

  /// Records a sale. [items] maps product id to quantity.
  /// Returns true when the server saved it, false when there was no internet
  /// and it was kept on this phone to send later.
  Future<bool> recordSale({
    required Map<String, int> items,
    required double discount,
    required String paymentMethod,
  }) async {
    final entry = _newPendingSale(items, discount, paymentMethod);
    if (!isOffline) {
      try {
        await api.post('/sales', _salePayload(entry));
        await refresh();
        return true;
      } on ApiException catch (exception) {
        if (!exception.network) rethrow;
        isOffline = true;
      }
    }
    // Same clientRef as the try above: if that sale did reach the server,
    // sending it again later returns the saved one instead of a copy.
    _queue.add(entry);
    _applyPendingStock();
    _updateRetryTimer();
    notifyListeners();
    await _saveQueue();
    return false;
  }

  /// Sends the current shop's offline sales. Returns how many were saved.
  Future<int> syncPendingSales() {
    final running = _syncRun;
    if (running != null) return running;
    // Claim the run before starting: the first request can report "back
    // online", which asks for a sync again while this one is starting.
    final done = Completer<int>();
    _syncRun = done.future;
    _sync().then(
      (saved) {
        _syncRun = null;
        done.complete(saved);
      },
      onError: (Object error, StackTrace stack) {
        _syncRun = null;
        done.completeError(error, stack);
      },
    );
    return done.future;
  }

  Future<int> _sync() async {
    final todo = [
      for (final entry in pendingSales)
        if (entry['error'] == null) entry,
    ];
    if (todo.isEmpty || !signedIn) return 0;
    var saved = 0;
    syncing = true;
    notifyListeners();
    try {
      for (final entry in todo) {
        try {
          final sale = await api.post('/sales', _salePayload(entry));
          _queue.remove(entry);
          _addSyncedSale(entry, sale);
          saved++;
        } on ApiException catch (exception) {
          final code = exception.statusCode;
          if (exception.network) {
            isOffline = true;
            break;
          }
          // Signed out, rate limited or a server problem: try again later.
          if (code == null || code == 401 || code == 429 || code >= 500) break;
          // Refused (for example not enough stock left): the user decides.
          entry['error'] = exception.message;
        }
        await _saveQueue();
      }
    } finally {
      syncing = false;
      _applyPendingStock();
      _updateRetryTimer();
      notifyListeners();
    }
    if (saved > 0) await _saveCache();
    return saved;
  }

  /// Tries a refused offline sale again (e.g. after adding stock).
  /// Returns null when it was saved, otherwise why it is still waiting.
  Future<String?> retryPendingSale(String clientRef) async {
    final entry = _findPending(clientRef);
    if (entry == null) return null;
    entry.remove('error');
    await _saveQueue();
    notifyListeners();
    await syncPendingSales();
    if (!_queue.contains(entry)) {
      unawaited(checkConnection());
      return null;
    }
    return entry['error'] as String? ??
        KooLocalizations.current.offlineStillWaiting;
  }

  /// Deletes an offline sale that should not be sent.
  Future<void> discardPendingSale(String clientRef) async {
    final entry = _findPending(clientRef);
    if (entry == null) return;
    _queue.remove(entry);
    _applyPendingStock();
    _updateRetryTimer();
    notifyListeners();
    await _saveQueue();
  }

  Map<String, dynamic>? _findPending(String clientRef) {
    for (final entry in _queue) {
      if (entry['clientRef'] == clientRef) return entry;
    }
    return null;
  }

  Map<String, dynamic> _newPendingSale(
    Map<String, int> items,
    double discount,
    String paymentMethod,
  ) {
    final lines = <Map<String, dynamic>>[];
    var subtotal = 0.0;
    for (final MapEntry(key: id, value: quantity) in items.entries) {
      final product = _productById(products, id);
      final unitPrice = _number(product?['sellingPrice']).toDouble();
      final lineTotal = (unitPrice * quantity * 100).round() / 100;
      subtotal += lineTotal;
      lines.add({
        'productId': id,
        'quantity': quantity,
        'name': '${product?['name'] ?? ''}',
        'unitPrice': unitPrice,
        'lineTotal': lineTotal,
      });
    }
    return {
      'clientRef': _uuid(),
      'shopId': _shopId,
      'soldAt': DateTime.now().toUtc().toIso8601String(),
      'items': lines,
      'discount': discount,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'total': max(0.0, subtotal - discount),
      'seller': {'email': email, 'phone': phone},
    };
  }

  Map<String, dynamic> _salePayload(Map<String, dynamic> entry) => {
    'items': [
      for (final line in entry['items'] as List)
        {'productId': (line as Map)['productId'], 'quantity': line['quantity']},
    ],
    'discount': entry['discount'],
    'paymentMethod': entry['paymentMethod'],
    'clientRef': entry['clientRef'],
    'soldAt': entry['soldAt'],
  };

  /// How an offline sale looks in sales lists (same shape as a server sale).
  Map<String, dynamic> _pendingSaleCard(Map<String, dynamic> entry) => {
    'id': 'offline-${entry['clientRef']}',
    'clientRef': entry['clientRef'],
    'pending': true,
    'syncError': entry['error'],
    'receiptNumber': KooLocalizations.current.offlineSaleLabel,
    'createdAt': entry['soldAt'],
    'status': 'COMPLETED',
    'paymentMethod': entry['paymentMethod'],
    'discount': entry['discount'],
    'subtotal': entry['subtotal'],
    'totalAmount': entry['total'],
    'user': entry['seller'],
    'items': [
      for (final line in entry['items'] as List)
        {
          'productId': (line as Map)['productId'],
          'product': {'name': line['name']},
          'quantity': line['quantity'],
          'unitPrice': line['unitPrice'],
          'lineTotal': line['lineTotal'],
        },
    ],
  };

  /// A sale reached the server: show the server's copy and take its items out
  /// of the saved stock, so the numbers stay right until the next refresh.
  void _addSyncedSale(Map<String, dynamic> entry, dynamic sale) {
    if (sale is Map) _serverSales.insert(0, sale);
    _serverProducts = _withStockTaken(_serverProducts, [entry]);
  }

  void _applyPendingStock() {
    products = _withStockTaken(_serverProducts, pendingSales);
  }

  static List<dynamic> _withStockTaken(
    List<dynamic> list,
    List<Map<String, dynamic>> entries,
  ) {
    final taken = <String, num>{};
    for (final entry in entries) {
      for (final line in entry['items'] as List) {
        final id = '${(line as Map)['productId']}';
        taken[id] = (taken[id] ?? 0) + _number(line['quantity']);
      }
    }
    if (taken.isEmpty) return List<dynamic>.from(list);
    return [
      for (final raw in list)
        if (raw is Map && taken.containsKey('${raw['id']}'))
          {
            ...raw,
            'quantity': _number(raw['quantity']) - taken['${raw['id']}']!,
          }
        else
          raw,
    ];
  }

  static Map? _productById(List<dynamic> list, String id) {
    for (final raw in list) {
      if (raw is Map && '${raw['id']}' == id) return raw;
    }
    return null;
  }

  static num _number(dynamic value) =>
      value is num ? value : num.tryParse('${value ?? ''}') ?? 0;

  static String _uuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  // ---------------------------------------------------------- Being offline

  void _onReachable(bool reachable) {
    if (reachable == !isOffline) return;
    isOffline = !reachable;
    _updateRetryTimer();
    notifyListeners();
    // Back online: send what waited.
    if (reachable && waitingSaleCount > 0) unawaited(syncPendingSales());
  }

  /// Called when the app comes back to the screen.
  void appResumed() {
    if (signedIn && (isOffline || waitingSaleCount > 0)) {
      unawaited(checkConnection());
    }
  }

  void _updateRetryTimer() {
    final interval = retryInterval;
    final needed =
        interval != null && signedIn && (isOffline || waitingSaleCount > 0);
    if (!needed) {
      _retryTimer?.cancel();
      _retryTimer = null;
      return;
    }
    _retryTimer ??= Timer.periodic(interval, (_) {
      if (_syncRun == null) unawaited(checkConnection());
    });
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _tokenRefreshes?.cancel();
    super.dispose();
  }

  // ------------------------------------------------------ Push notifications

  /// The app language for notifications: the one picked in Koo, else the
  /// phone's (when Koo has it), else English.
  String get _notificationLanguage {
    final code =
        locale.value?.languageCode ??
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return const ['en', 'am', 'om'].contains(code) ? code : 'en';
  }

  /// Tells the server where to send this account's notifications. Owners are
  /// asked to allow notifications. Without internet nothing happens; it is
  /// tried again after the next successful refresh.
  Future<void> registerDevice() async {
    final push = this.push;
    if (push == null || !signedIn || role == 'SUPERADMIN') return;
    try {
      _tokenRefreshes ??= push.tokenRefreshes.listen((_) {
        _deviceToken = null;
        unawaited(registerDevice());
      });
      if (isOwner) await push.requestPermission();
      final token = await push.token();
      final language = _notificationLanguage;
      if (token == null || !signedIn) return;
      if (token == _deviceToken && language == _deviceLanguage) return;
      await api.post('/devices', {
        'token': token,
        'platform': push.platform,
        'language': language,
      });
      _deviceToken = token;
      _deviceLanguage = language;
    } catch (exception) {
      debugPrint('Koo push: could not register this phone: $exception');
    }
  }

  /// On sign-out: the server forgets this phone, and its address is replaced
  /// so nothing more arrives for this account, even if the server missed it.
  Future<void> _unregisterDevice() async {
    final push = this.push;
    final token = _deviceToken;
    _deviceToken = null;
    _deviceLanguage = null;
    if (push == null) return;
    try {
      if (token != null && api.token != null) {
        await api
            .post('/devices/remove', {'token': token})
            .timeout(const Duration(seconds: 4));
      }
    } catch (_) {}
    try {
      await push.deleteToken().timeout(const Duration(seconds: 4));
    } catch (_) {}
  }

  /// A notification was tapped: show its shop's sales.
  Future<void> openNotification(Map<String, String> data) async {
    if (!signedIn || role == 'SUPERADMIN') return;
    final shopId = data['shopId'];
    try {
      final otherShop =
          shopId != null &&
          shopId != _shopId &&
          shops.any((shop) => shop is Map && '${shop['id']}' == shopId);
      if (otherShop) {
        await switchShop(shopId);
      } else {
        await refresh();
      }
    } catch (_) {
      // The saved data still shows; errors appear where data is used.
    }
    setTab(isOwner ? 2 : 0);
  }

  /// A notification arrived while Koo is open: load the new sale.
  Future<void> notificationReceived(Map<String, String> data) async {
    if (!signedIn || data['shopId'] != _shopId) return;
    await checkConnection();
  }

  // ---------------------------------------------------- Saved on this phone

  Map<String, dynamic>? get _claims =>
      api.token == null ? null : _claimsFromToken(api.token!);
  String? get _userId => _claims?['sub'] as String?;
  String? get currentUserId => _userId;
  String? get _shopId => _claims?['shopId'] as String?;

  static String _safe(String id) =>
      id.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\-]'), '_');
  static String _cacheName(String user) => 'cache_${_safe(user)}';
  static String _queueName(String user) => 'queue_${_safe(user)}';

  /// Runs a storage task; a storage problem never stops the app.
  Future<T?> _storage<T>(Future<T> Function(OfflineStore store) task) async {
    final store = offline;
    if (store == null) return null;
    try {
      return await task(store);
    } catch (exception) {
      debugPrint('Koo offline storage: $exception');
      return null;
    }
  }

  Future<void> _saveCache() async {
    final user = _userId;
    if (user == null || role == 'SUPERADMIN') return;
    await _storage(
      (store) => store.write(_cacheName(user), {
        'version': 1,
        'shopId': _shopId,
        'role': role,
        'savedAt': lastSyncedAt?.toUtc().toIso8601String(),
        'dashboard': dashboard,
        'subscription': subscription,
        'products': _serverProducts,
        'categories': categories,
        'sales': _serverSales,
        'purchases': purchases,
        'expenses': expenses,
        'requestedItems': requestedItems,
        'shops': shops,
        'maxOwnedShops': maxOwnedShops,
        'ownedCount': ownedShopCount,
        'topProductIds': topProductIds,
      }),
    );
  }

  /// Loads the data saved for this account and shop. Returns false if none.
  Future<bool> _loadCache() async {
    final user = _userId;
    if (user == null || role == 'SUPERADMIN') return false;
    final data = await _storage((store) => store.read(_cacheName(user)));
    if (data == null ||
        data['version'] != 1 ||
        data['shopId'] != _shopId ||
        data['role'] != role) {
      return false;
    }
    try {
      dashboard = Map<String, dynamic>.from(data['dashboard'] as Map);
      subscription = Map<String, dynamic>.from(data['subscription'] as Map);
      _serverProducts = List<dynamic>.from(data['products'] as List);
      categories = List<dynamic>.from(data['categories'] as List);
      _serverSales = List<dynamic>.from(data['sales'] as List);
      purchases = List<dynamic>.from(data['purchases'] as List);
      expenses = List<dynamic>.from(data['expenses'] as List);
      requestedItems = List<dynamic>.from(
        data['requestedItems'] as List? ?? const [],
      );
      _applyShops(data);
      topProductIds = [for (final id in data['topProductIds'] as List) '$id'];
      lastSyncedAt =
          DateTime.tryParse('${data['savedAt']}')?.toLocal() ?? DateTime.now();
    } catch (_) {
      return false;
    }
    _applyPendingStock();
    return true;
  }

  Future<void> _saveQueue() async {
    final user = _userId;
    if (user == null) return;
    await _storage((store) {
      if (_queue.isEmpty) return store.delete(_queueName(user));
      return store.write(_queueName(user), {'version': 1, 'sales': _queue});
    });
  }

  Future<void> _loadQueue() async {
    _queue.clear();
    final user = _userId;
    if (user == null) return;
    final data = await _storage((store) => store.read(_queueName(user)));
    for (final raw in data?['sales'] as List? ?? const []) {
      if (raw is Map) _queue.add(Map<String, dynamic>.from(raw));
    }
  }

  Future<void> _perform(Future<void> Function() task) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await task();
    } on ApiException catch (exception) {
      error = exception.message;
      rethrow;
    } catch (exception) {
      error = exception.toString();
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> runAction(Future<void> Function() task) => _perform(task);
  void setTab(int value) {
    selectedTab = value;
    notifyListeners();
  }

  void clearError() {
    error = null;
    notifyListeners();
  }

  Map<String, dynamic>? _claimsFromToken(String token) {
    try {
      return Map<String, dynamic>.from(
        jsonDecode(
              utf8.decode(
                base64Url.decode(base64Url.normalize(token.split('.')[1])),
              ),
            )
            as Map,
      );
    } catch (_) {
      return null;
    }
  }
}
