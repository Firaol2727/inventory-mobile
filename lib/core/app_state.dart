import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'api_client.dart';
import 'app_lock.dart';
import 'secure_store.dart';
import 'token_store.dart';

class AppState extends ChangeNotifier {
  AppState(this.api, this.tokenStore, {this.appLock, this.settings});
  final ApiClient api;
  final TokenStore tokenStore;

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
  List<dynamic> products = [];
  List<dynamic> categories = [];
  List<dynamic> sales = [];
  List<dynamic> purchases = [];
  List<dynamic> expenses = [];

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
        try {
          await refresh();
        } on ApiException catch (exception) {
          if (exception.statusCode == 401) {
            await signOut();
          } else {
            error = exception.message;
          }
        } catch (exception) {
          error = exception.toString();
        }
      }
    } finally {
      ready = true;
      notifyListeners();
    }
  }

  /// Signs in or signs up. [identifier] is a phone number or an email.
  Future<void> authenticate({
    required String identifier,
    required String password,
    required bool register,
    String? fullName,
    String? shopName,
  }) async {
    await _perform(() async {
      final response =
          await api.post(register ? '/auth/register' : '/auth/login', {
                'identifier': identifier.trim(),
                'password': password,
                if (register && (fullName ?? '').trim().isNotEmpty)
                  'fullName': fullName!.trim(),
                if (register && (shopName ?? '').trim().isNotEmpty)
                  'shopName': shopName!.trim(),
              })
              as Map;
      await _applySession(response);
    });
  }

  /// Switches the session to another shop the user belongs to.
  /// Call through [runAction] (e.g. performAction) so errors reach the UI.
  Future<void> switchShop(String shopId) async {
    final response = await api.post('/shops/$shopId/switch') as Map;
    await _applySession(response);
  }

  /// Creates a new shop owned by this user and switches to it.
  Future<void> createShop(String name) async {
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
  }

  Future<void> signOut() async {
    // The PIN belongs to this sign-in; the next account starts without one.
    await appLock?.clear();
    api.token = null;
    email = null;
    phone = null;
    role = 'OWNER';
    await tokenStore.delete();
    dashboard = {};
    subscription = {};
    products = [];
    categories = [];
    sales = [];
    purchases = [];
    expenses = [];
    shops = [];
    ownedShopCount = 0;
    topProductIds = [];
    selectedTab = 0;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (role == 'SUPERADMIN') {
      dashboard = {};
      subscription = {};
      products = [];
      categories = [];
      sales = [];
      purchases = [];
      expenses = [];
      notifyListeners();
      return;
    }
    if (role == 'SALES') {
      final results = await Future.wait([
        api.get('/products'),
        api.get('/sales'),
        api.get('/categories'),
        api.get('/shops/me/subscription'),
        api.get('/shops/mine'),
        api.get('/sales/top-products'),
      ]);
      products = List<dynamic>.from(results[0] as List);
      sales = List<dynamic>.from(results[1] as List);
      categories = List<dynamic>.from(results[2] as List);
      dashboard = {};
      subscription = Map<String, dynamic>.from(results[3] as Map);
      _applyShops(results[4]);
      _applyTopProducts(results[5]);
      purchases = [];
      expenses = [];
      notifyListeners();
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
    ]);
    categories = List<dynamic>.from(loadedCategories as List);
    dashboard = Map<String, dynamic>.from(results[0] as Map);
    products = List<dynamic>.from(results[1] as List);
    sales = List<dynamic>.from(results[2] as List);
    purchases = List<dynamic>.from(results[3] as List);
    expenses = List<dynamic>.from(results[4] as List);
    subscription = Map<String, dynamic>.from(results[5] as Map);
    _applyShops(results[6]);
    _applyTopProducts(results[7]);
    notifyListeners();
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
