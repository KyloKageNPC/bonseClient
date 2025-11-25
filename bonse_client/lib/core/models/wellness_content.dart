enum WellnessCategory {
  breathing,
  mindfulness,
  meditation,
  exercise,
  nutrition,
  sleep,
  selfCare,
  motivation,
  general,
}

enum ContentType {
  tip,
  article,
  video,
  exercise,
}

class WellnessContent {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final WellnessCategory category;
  final ContentType contentType;
  final String? videoUrl;
  final String? articleContent;
  final int? durationMinutes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  WellnessContent({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.category,
    required this.contentType,
    this.videoUrl,
    this.articleContent,
    this.durationMinutes,
    required this.createdAt,
    this.updatedAt,
  });

  factory WellnessContent.fromJson(Map<String, dynamic> json) {
    return WellnessContent(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['image_url'],
      category: _parseCategory(json['category']),
      contentType: _parseContentType(json['content_type']),
      videoUrl: json['video_url'],
      articleContent: json['article_content'],
      durationMinutes: json['duration_minutes'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'category': category.name,
      'content_type': contentType.name,
      'video_url': videoUrl,
      'article_content': articleContent,
      'duration_minutes': durationMinutes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static WellnessCategory _parseCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'breathing':
        return WellnessCategory.breathing;
      case 'mindfulness':
        return WellnessCategory.mindfulness;
      case 'meditation':
        return WellnessCategory.meditation;
      case 'exercise':
        return WellnessCategory.exercise;
      case 'nutrition':
        return WellnessCategory.nutrition;
      case 'sleep':
        return WellnessCategory.sleep;
      case 'self_care':
      case 'selfcare':
        return WellnessCategory.selfCare;
      case 'motivation':
        return WellnessCategory.motivation;
      default:
        return WellnessCategory.general;
    }
  }

  static ContentType _parseContentType(String? type) {
    switch (type?.toLowerCase()) {
      case 'tip':
        return ContentType.tip;
      case 'article':
        return ContentType.article;
      case 'video':
        return ContentType.video;
      case 'exercise':
        return ContentType.exercise;
      default:
        return ContentType.tip;
    }
  }

  String get categoryDisplayName {
    switch (category) {
      case WellnessCategory.breathing:
        return 'Breathing';
      case WellnessCategory.mindfulness:
        return 'Mindfulness';
      case WellnessCategory.meditation:
        return 'Meditation';
      case WellnessCategory.exercise:
        return 'Exercise';
      case WellnessCategory.nutrition:
        return 'Nutrition';
      case WellnessCategory.sleep:
        return 'Sleep';
      case WellnessCategory.selfCare:
        return 'Self Care';
      case WellnessCategory.motivation:
        return 'Motivation';
      case WellnessCategory.general:
        return 'General';
    }
  }

  String get contentTypeDisplayName {
    switch (contentType) {
      case ContentType.tip:
        return 'Tip';
      case ContentType.article:
        return 'Article';
      case ContentType.video:
        return 'Video';
      case ContentType.exercise:
        return 'Exercise';
    }
  }

  WellnessContent copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    WellnessCategory? category,
    ContentType? contentType,
    String? videoUrl,
    String? articleContent,
    int? durationMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WellnessContent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      contentType: contentType ?? this.contentType,
      videoUrl: videoUrl ?? this.videoUrl,
      articleContent: articleContent ?? this.articleContent,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
