import 'package:flutter/foundation.dart';

import '../data/core_api_client.dart';
import '../domain/errors.dart';
import '../domain/models.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._core);

  final CoreApiClient _core;

  AuthSession? _session;
  bool _loading = false;
  String? _error;

  AuthSession? get session => _session;
  String? get token => _session?.token;
  bool get isLoggedIn => _session != null;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> login(String email, String password) => _run(() async {
        final token = await _core.login(email: email, password: password);
        _session = AuthSession(token: token, email: email);
      });

  Future<void> register(String email, String password, String fullName) => _run(() async {
        await _core.register(email: email, password: password, fullName: fullName);
        final token = await _core.login(email: email, password: password);
        _session = AuthSession(token: token, email: email);
      });

  void logout() {
    _session = null;
    _error = null;
    notifyListeners();
  }

  void expire(String message) {
    _session = null;
    _error = message;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } on AppException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
