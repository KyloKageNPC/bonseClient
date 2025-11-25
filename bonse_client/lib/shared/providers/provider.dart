class Provider {
  final String id;
  final String fullName;
  final String email;
  final String? profileImageUrl;
  final String? bio;
  final List<String> specialties;
  final List<Qualification> qualifications;
  final double? rating;
  final int? reviewCount;
  final int consultationLength; // in minutes
  final int bufferTime; // in minutes
  final double pricePerSession;
  final String? welcomeMessage;
  final String? brandColor;
  final String? logoUrl;
  final bool isAvailable;
  final DateTime createdAt;

  Provider({
    required this.id,
    required this.fullName,
    required this.email,
    this.profileImageUrl,
    this.bio,
    this.specialties = const [],
    this.qualifications = const [],
    this.rating,
    this.reviewCount,
    required this.consultationLength,
    this.bufferTime = 10,
    required this.pricePerSession,
    this.welcomeMessage,
    this.brandColor,
    this.logoUrl,
    this.isAvailable = true,
    required this.createdAt,
  });

  factory Provider.fromJson(Map<String, dynamic> json) {
    return Provider(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      profileImageUrl: json['profile_image_url'],
      bio: json['bio'],
      specialties: json['specialties'] != null
          ? List<String>.from(json['specialties'])
          : [],
      qualifications: json['qualifications'] != null
          ? (json['qualifications'] as List)
              .map((q) => Qualification.fromJson(q))
              .toList()
          : [],
      rating: json['rating']?.toDouble(),
      reviewCount: json['review_count'],
      consultationLength: json['consultation_length'] ?? 60,
      bufferTime: json['buffer_time'] ?? 10,
      pricePerSession: (json['price_per_session'] ?? 0).toDouble(),
      welcomeMessage: json['welcome_message'],
      brandColor: json['brand_color'],
      logoUrl: json['logo_url'],
      isAvailable: json['is_available'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'profile_image_url': profileImageUrl,
      'bio': bio,
      'specialties': specialties,
      'qualifications': qualifications.map((q) => q.toJson()).toList(),
      'rating': rating,
      'review_count': reviewCount,
      'consultation_length': consultationLength,
      'buffer_time': bufferTime,
      'price_per_session': pricePerSession,
      'welcome_message': welcomeMessage,
      'brand_color': brandColor,
      'logo_url': logoUrl,
      'is_available': isAvailable,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Qualification {
  final String title;
  final String institution;
  final int? year;
  final String? certificateUrl;

  Qualification({
    required this.title,
    required this.institution,
    this.year,
    this.certificateUrl,
  });

  factory Qualification.fromJson(Map<String, dynamic> json) {
    return Qualification(
      title: json['title'] ?? '',
      institution: json['institution'] ?? '',
      year: json['year'],
      certificateUrl: json['certificate_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'institution': institution,
      'year': year,
      'certificate_url': certificateUrl,
    };
  }
}
