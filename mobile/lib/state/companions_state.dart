import 'package:flutter/foundation.dart';

import '../data/profiles_api_client.dart';
import '../domain/errors.dart';
import '../domain/models.dart';
import 'auth_state.dart';

class CompanionsState extends ChangeNotifier {
  CompanionsState(this._profiles, this._auth) {
    _auth.addListener(_onAuthChanged);
  }

  final ProfilesApiClient _profiles;
  final AuthState _auth;

  List<Companion> _companions = const [];
  String? _service;
  bool _loading = false;
  String? _error;

  List<Companion> get companions => _companions;
  String? get service => _service;
  bool get loading => _loading;
  String? get error => _error;

  Companion? byId(int userId) {
    for (final c in _companions) {
      if (c.userId == userId) return c;
    }
    return null;
  }

  Future<void> load({String? service, bool keepFilter = false}) async {
    if (!keepFilter) _service = service;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _companions = await _profiles.companions(_auth.token!, service: _service);
    } on UnauthorizedException catch (e) {
      _auth.expire(e.message);
    } on AppException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<List<Review>> fetchReviews(int companionId) =>
      _guard(() => _profiles.reviews(_auth.token!, companionId));

  Future<Review> createReview({
    required int bookingId,
    required int companionId,
    required int rating,
    String? comment,
  }) =>
      _guard(() => _profiles.createReview(
            _auth.token!,
            bookingId: bookingId,
            companionId: companionId,
            rating: rating,
            comment: comment,
          ));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on UnauthorizedException catch (e) {
      _auth.expire(e.message);
      rethrow;
    }
  }

  void _onAuthChanged() {
    if (!_auth.isLoggedIn) {
      _companions = const [];
      _service = null;
      _error = null;
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
