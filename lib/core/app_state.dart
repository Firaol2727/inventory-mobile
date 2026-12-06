import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'token_store.dart';

class AppState extends ChangeNotifier {
  AppState(this.api, this.tokenStore);
  final ApiClient api;
  final TokenStore tokenStore;
  bool ready = false;
  bool busy = false;
  String? error;
  String? email;
  String role = 'OWNER';
  int selectedTab = 0;
  Map<String, dynamic> dashboard = {};
  Map<String, dynamic> subscription = {};
  List<dynamic> products = [];
  List<dynamic> categories = [];
  List<dynamic> sales = [];
  List<dynamic> purchases = [];
  List<dynamic> expenses = [];

  bool get signedIn => api.token != null;
  bool get isOwner => role == 'OWNER';

  Future<void> initialize() async {
    try {
      api.token = await tokenStore.read();
      if (api.token != null) {
        final claims = _claimsFromToken(api.token!);
        email = claims?['email'] as String?;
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

  Future<void> authenticate({
    required String email,
    required String password,
    required bool register,
    String? fullName,
    String? shopName,
  }) async {
    await _perform(() async {
      final response =
          await api.post(register ? '/auth/register' : '/auth/login', {
                'email': email.trim(),
                'password': password,
                if (register && (fullName ?? '').trim().isNotEmpty)
                  'fullName': fullName!.trim(),
                if (register && (shopName ?? '').trim().isNotEmpty)
                  'shopName': shopName!.trim(),
              })
              as Map;
      api.token = response['accessToken'] as String;
      this.email = (response['user'] as Map?)?['email'] as String? ?? email;
      role = (response['user'] as Map?)?['role'] as String? ?? 'OWNER';
      selectedTab = 0;
      await tokenStore.write(api.token!);
      await refresh();
    });
  }

  Future<void> signOut() async {
    api.token = null;
    email = null;
    role = 'OWNER';
    await tokenStore.delete();
    dashboard = {};
    subscription = {};
    products = [];
    categories = [];
    sales = [];
    purchases = [];
    expenses = [];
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
      ]);
      products = List<dynamic>.from(results[0] as List);
      sales = List<dynamic>.from(results[1] as List);
      categories = List<dynamic>.from(results[2] as List);
      dashboard = {};
      subscription = Map<String, dynamic>.from(results[3] as Map);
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
    ]);
    categories = List<dynamic>.from(loadedCategories as List);
    dashboard = Map<String, dynamic>.from(results[0] as Map);
    products = List<dynamic>.from(results[1] as List);
    sales = List<dynamic>.from(results[2] as List);
    purchases = List<dynamic>.from(results[3] as List);
    expenses = List<dynamic>.from(results[4] as List);
    subscription = Map<String, dynamic>.from(results[5] as Map);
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
