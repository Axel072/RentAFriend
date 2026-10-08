import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/errors.dart';
import '../domain/models.dart';

class CoreApiClient {
  CoreApiClient({required this.baseUrl, http.Client? client}) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<User> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final json = await _send(
      'POST',
      '/auth/register',
      body: {'email': email, 'password': password, 'full_name': fullName},
    ) as Map<String, dynamic>;
    return User(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: json['role'] as String,
    );
  }

  Future<String> login({required String email, required String password}) async {
    final json = await _send('POST', '/auth/login', body: {'email': email, 'password': password})
        as Map<String, dynamic>;
    return json['token'] as String;
  }

  Future<Booking> createBooking(
    String token, {
    required int companionId,
    required String serviceType,
    required DateTime bookingDate,
    required int hours,
  }) async {
    final json = await _send(
      'POST',
      '/bookings',
      token: token,
      body: {
        'companion_id': companionId,
        'service_type': serviceType,
        'booking_date': bookingDate.toUtc().toIso8601String(),
        'hours': hours,
      },
    ) as Map<String, dynamic>;
    return _booking(json);
  }

  Future<List<Booking>> listBookings(String token) async {
    final json = await _send('GET', '/bookings', token: token) as List<dynamic>;
    return json.map((e) => _booking(e as Map<String, dynamic>)).toList();
  }

  Booking _booking(Map<String, dynamic> j) => Booking(
        id: j['id'] as int,
        clientId: j['client_id'] as int,
        companionId: j['companion_id'] as int,
        serviceType: j['service_type'] as String,
        bookingDate: DateTime.parse(j['booking_date'] as String).toLocal(),
        hours: j['hours'] as int,
        status: j['status'] as String,
      );

  Future<dynamic> _send(String method, String path, {String? token, Map<String, dynamic>? body}) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    request.headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);

    http.Response response;
    try {
      response = await http.Response.fromStream(
        await _client.send(request).timeout(const Duration(seconds: 15)),
      );
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }

    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return decoded;
    throw _toDomainError(response.statusCode, decoded, path);
  }

  AppException _toDomainError(int status, dynamic body, String path) {
    final message = body is Map<String, dynamic> ? body['error'] as String? : null;
    switch (status) {
      case 400:
        return const InvalidInputException();
      case 401:
        return path == '/auth/login' ? const InvalidCredentialsException() : const UnauthorizedException();
      case 404:
        return message == 'companion not found'
            ? const NotFoundException('El acompañante no existe.')
            : const NotFoundException();
      case 409:
        return const EmailTakenException();
      default:
        return const ServerException();
    }
  }
}
