import 'package:flutter/foundation.dart';

import '../data/core_api_client.dart';
import '../domain/errors.dart';
import '../domain/models.dart';
import 'auth_state.dart';

class BookingsState extends ChangeNotifier {
  BookingsState(this._core, this._auth) {
    _auth.addListener(_onAuthChanged);
  }

  final CoreApiClient _core;
  final AuthState _auth;

  List<Booking> _bookings = const [];
  bool _loading = false;
  String? _error;

  List<Booking> get bookings => _bookings;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _bookings = await _core.listBookings(_auth.token!);
    } on UnauthorizedException catch (e) {
      _auth.expire(e.message);
    } on AppException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> create({
    required int companionId,
    required String serviceType,
    required DateTime bookingDate,
    required int hours,
  }) async {
    try {
      final booking = await _core.createBooking(
        _auth.token!,
        companionId: companionId,
        serviceType: serviceType,
        bookingDate: bookingDate,
        hours: hours,
      );
      _bookings = [booking, ..._bookings];
      notifyListeners();
    } on UnauthorizedException catch (e) {
      _auth.expire(e.message);
      rethrow;
    }
  }

  void _onAuthChanged() {
    if (!_auth.isLoggedIn) {
      _bookings = const [];
      _error = null;
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
