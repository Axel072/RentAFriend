import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/errors.dart';
import '../domain/models.dart';

class ProfilesApiClient {
  ProfilesApiClient({required this.baseUrl, http.Client? client}) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  static const _companionFields = 'userId name bio languages city services hourlyRate';
  static const _reviewFields = 'id bookingId companionId clientId rating comment createdAt';

  Future<List<Companion>> companions(String token, {String? service}) async {
    final data = await _query(
      token,
      'query(\$service: String) { companions(service: \$service) { $_companionFields } }',
      {'service': service},
    );
    return (data['companions'] as List<dynamic>)
        .map((e) => _companion(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Review>> reviews(String token, int companionId) async {
    final data = await _query(
      token,
      'query(\$companionId: Int!) { reviews(companionId: \$companionId) { $_reviewFields } }',
      {'companionId': companionId},
    );
    return (data['reviews'] as List<dynamic>).map((e) => _review(e as Map<String, dynamic>)).toList();
  }

  Future<Review> createReview(
    String token, {
    required int bookingId,
    required int companionId,
    required int rating,
    String? comment,
  }) async {
    final data = await _query(
      token,
      'mutation(\$bookingId: Int!, \$companionId: Int!, \$rating: Int!, \$comment: String) { '
      'createReview(bookingId: \$bookingId, companionId: \$companionId, rating: \$rating, comment: \$comment) '
      '{ $_reviewFields } }',
      {'bookingId': bookingId, 'companionId': companionId, 'rating': rating, 'comment': comment},
    );
    return _review(data['createReview'] as Map<String, dynamic>);
  }

  Companion _companion(Map<String, dynamic> j) => Companion(
        userId: j['userId'] as int,
        name: j['name'] as String,
        bio: j['bio'] as String?,
        languages: (j['languages'] as List<dynamic>).cast<String>(),
        city: j['city'] as String?,
        services: (j['services'] as List<dynamic>).cast<String>(),
        hourlyRate: j['hourlyRate'] as int,
      );

  Review _review(Map<String, dynamic> j) => Review(
        id: j['id'] as String,
        bookingId: j['bookingId'] as int,
        companionId: j['companionId'] as int,
        clientId: j['clientId'] as int,
        rating: j['rating'] as int,
        comment: j['comment'] as String?,
        createdAt: DateTime.parse(j['createdAt'] as String).toLocal(),
      );

  Future<Map<String, dynamic>> _query(String token, String query, Map<String, dynamic> variables) async {
    http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$baseUrl/graphql'),
            headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
            body: jsonEncode({'query': query, 'variables': variables}),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }

    if (response.statusCode == 401) throw const UnauthorizedException();
    if (response.statusCode == 400) throw const InvalidInputException();
    if (response.statusCode >= 500) throw const ServerException();

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final errors = body['errors'] as List<dynamic>?;
    if (errors != null && errors.isNotEmpty) {
      throw _translate((errors.first as Map<String, dynamic>)['message'] as String? ?? '');
    }
    return body['data'] as Map<String, dynamic>;
  }

  AppException _translate(String message) {
    switch (message) {
      case 'invalid input':
        return const InvalidInputException('Datos inválidos. La calificación debe estar entre 1 y 5.');
      case 'companion not found':
        return const NotFoundException('El acompañante no existe.');
      case 'unauthorized':
        return const UnauthorizedException();
      default:
        return const ServerException();
    }
  }
}
