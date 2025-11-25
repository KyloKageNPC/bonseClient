import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String email;
  final String? fullName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final String role; // 'client' or 'provider'
  final bool isDemographicsConsented;
  final Demographics? demographics;
  final NotificationPreferences? notificationPreferences;
  final String? timeZone;
  final DateTime createdAt;
  final DateTime? updatedAt;

  User({
    required this.id,
    required this.email,
    this.fullName,
    this.phoneNumber,
    this.profileImageUrl,
    required this.role,
    this.isDemographicsConsented = false,
    this.demographics,
    this.notificationPreferences,
    this.timeZone,
    required this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'],
      phoneNumber: json['phone_number'],
      profileImageUrl: json['profile_image_url'],
      role: json['role'] ?? 'client',
      isDemographicsConsented: json['is_demographics_consented'] ?? false,
      demographics: json['demographics'] != null
          ? Demographics.fromJson(json['demographics'])
          : null,
      notificationPreferences: json['notification_preferences'] != null
          ? NotificationPreferences.fromJson(json['notification_preferences'])
          : null,
      timeZone: json['time_zone'],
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
      'email': email,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'profile_image_url': profileImageUrl,
      'role': role,
      'is_demographics_consented': isDemographicsConsented,
      'demographics': demographics?.toJson(),
      'notification_preferences': notificationPreferences?.toJson(),
      'time_zone': timeZone,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    String? role,
    bool? isDemographicsConsented,
    Demographics? demographics,
    NotificationPreferences? notificationPreferences,
    String? timeZone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      isDemographicsConsented: isDemographicsConsented ?? this.isDemographicsConsented,
      demographics: demographics ?? this.demographics,
      notificationPreferences: notificationPreferences ?? this.notificationPreferences,
      timeZone: timeZone ?? this.timeZone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Demographics {
  final String? age;
  final String? gender;
  final String? ethnicity;
  final String? location;
  final Map<String, dynamic>? additionalData;

  Demographics({
    this.age,
    this.gender,
    this.ethnicity,
    this.location,
    this.additionalData,
  });

  factory Demographics.fromJson(Map<String, dynamic> json) {
    return Demographics(
      age: json['age'],
      gender: json['gender'],
      ethnicity: json['ethnicity'],
      location: json['location'],
      additionalData: json['additional_data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'gender': gender,
      'ethnicity': ethnicity,
      'location': location,
      'additional_data': additionalData,
    };
  }
}

class NotificationPreferences {
  final bool email;
  final bool sms;
  final bool push;
  final bool appointmentReminders;
  final bool taskReminders;
  final bool promotions;

  NotificationPreferences({
    this.email = true,
    this.sms = true,
    this.push = true,
    this.appointmentReminders = true,
    this.taskReminders = true,
    this.promotions = false,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      email: json['email'] ?? true,
      sms: json['sms'] ?? true,
      push: json['push'] ?? true,
      appointmentReminders: json['appointment_reminders'] ?? true,
      taskReminders: json['task_reminders'] ?? true,
      promotions: json['promotions'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'sms': sms,
      'push': push,
      'appointment_reminders': appointmentReminders,
      'task_reminders': taskReminders,
      'promotions': promotions,
    };
  }
}
