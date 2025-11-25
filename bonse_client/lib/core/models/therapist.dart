import 'package:cloud_firestore/cloud_firestore.dart';

class Therapist {
  final String id;
  final String fullName;
  final String? profileImageUrl;
  final String? credentials;
  final String? bio;
  final List<String> specialties;
  final List<String> languages;
  final int yearsOfExperience;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final TherapistPricing pricing;
  final List<String> sessionTypes; // 'video', 'audio', 'messaging'
  final DateTime createdAt;
  final DateTime? updatedAt;

  Therapist({
    required this.id,
    required this.fullName,
    this.profileImageUrl,
    this.credentials,
    this.bio,
    required this.specialties,
    required this.languages,
    this.yearsOfExperience = 0,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isAvailable = false,
    required this.pricing,
    required this.sessionTypes,
    required this.createdAt,
    this.updatedAt,
  });

  factory Therapist.fromJson(Map<String, dynamic> json) {
    return Therapist(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      profileImageUrl: json['profile_image_url'],
      credentials: json['credentials'],
      bio: json['bio'],
      specialties: List<String>.from(json['specialties'] ?? []),
      languages: List<String>.from(json['languages'] ?? []),
      yearsOfExperience: json['years_of_experience'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: json['review_count'] ?? 0,
      isAvailable: json['is_available'] ?? false,
      pricing: TherapistPricing.fromJson(json['pricing'] ?? {}),
      sessionTypes: List<String>.from(json['session_types'] ?? []),
      createdAt: json['created_at'] is Timestamp
          ? (json['created_at'] as Timestamp).toDate()
          : DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? (json['updated_at'] is Timestamp
              ? (json['updated_at'] as Timestamp).toDate()
              : DateTime.parse(json['updated_at']))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'profile_image_url': profileImageUrl,
      'credentials': credentials,
      'bio': bio,
      'specialties': specialties,
      'languages': languages,
      'years_of_experience': yearsOfExperience,
      'rating': rating,
      'review_count': reviewCount,
      'is_available': isAvailable,
      'pricing': pricing.toJson(),
      'session_types': sessionTypes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class TherapistPricing {
  final double videoSessionPrice;
  final double audioSessionPrice;
  final double messagingPrice;
  final String currency;

  TherapistPricing({
    required this.videoSessionPrice,
    required this.audioSessionPrice,
    required this.messagingPrice,
    this.currency = 'USD',
  });

  factory TherapistPricing.fromJson(Map<String, dynamic> json) {
    return TherapistPricing(
      videoSessionPrice: (json['video_session_price'] ?? 0).toDouble(),
      audioSessionPrice: (json['audio_session_price'] ?? 0).toDouble(),
      messagingPrice: (json['messaging_price'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'video_session_price': videoSessionPrice,
      'audio_session_price': audioSessionPrice,
      'messaging_price': messagingPrice,
      'currency': currency,
    };
  }
}

class TherapistReview {
  final String id;
  final String therapistId;
  final String clientId;
  final String clientName;
  final double rating;
  final String? comment;
  final DateTime createdAt;

  TherapistReview({
    required this.id,
    required this.therapistId,
    required this.clientId,
    required this.clientName,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory TherapistReview.fromJson(Map<String, dynamic> json) {
    return TherapistReview(
      id: json['id'] ?? '',
      therapistId: json['therapist_id'] ?? '',
      clientId: json['client_id'] ?? '',
      clientName: json['client_name'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'],
      createdAt: json['created_at'] is Timestamp
          ? (json['created_at'] as Timestamp).toDate()
          : DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'therapist_id': therapistId,
      'client_id': clientId,
      'client_name': clientName,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
