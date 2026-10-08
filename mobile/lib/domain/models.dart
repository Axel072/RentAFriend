class User {
  const User({required this.id, required this.email, required this.fullName, required this.role});

  final int id;
  final String email;
  final String fullName;
  final String role;
}

class AuthSession {
  const AuthSession({required this.token, required this.email});

  final String token;
  final String email;
}

class Companion {
  const Companion({
    required this.userId,
    required this.name,
    required this.languages,
    required this.services,
    required this.hourlyRate,
    this.bio,
    this.city,
  });

  final int userId;
  final String name;
  final String? bio;
  final List<String> languages;
  final String? city;
  final List<String> services;
  final int hourlyRate;
}

class Booking {
  const Booking({
    required this.id,
    required this.clientId,
    required this.companionId,
    required this.serviceType,
    required this.bookingDate,
    required this.hours,
    required this.status,
  });

  final int id;
  final int clientId;
  final int companionId;
  final String serviceType;
  final DateTime bookingDate;
  final int hours;
  final String status;
}

class Review {
  const Review({
    required this.id,
    required this.bookingId,
    required this.companionId,
    required this.clientId,
    required this.rating,
    required this.createdAt,
    this.comment,
  });

  final String id;
  final int bookingId;
  final int companionId;
  final int clientId;
  final int rating;
  final String? comment;
  final DateTime createdAt;
}
