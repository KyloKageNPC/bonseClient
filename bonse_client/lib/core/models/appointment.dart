import '../../shared/providers/provider.dart';

enum AppointmentStatus {
  booked,
  confirmed,
  inWaitingRoom,
  inSession,
  completed,
  cancelled,
  noShow,
}

class Appointment {
  final String id;
  final String clientId;
  final String providerId;
  final Provider? provider;
  final DateTime scheduledAt;
  final DateTime scheduledEnd;
  final AppointmentStatus status;
  final String serviceType;
  final double price;
  final String? meetingLink;
  final String? notes;
  final String? cancellationReason;
  final DateTime? joinedWaitingRoomAt;
  final DateTime? sessionStartedAt;
  final DateTime? sessionEndedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Appointment({
    required this.id,
    required this.clientId,
    required this.providerId,
    this.provider,
    required this.scheduledAt,
    required this.scheduledEnd,
    required this.status,
    required this.serviceType,
    required this.price,
    this.meetingLink,
    this.notes,
    this.cancellationReason,
    this.joinedWaitingRoomAt,
    this.sessionStartedAt,
    this.sessionEndedAt,
    required this.createdAt,
    this.updatedAt,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? '',
      clientId: json['client_id'] ?? '',
      providerId: json['provider_id'] ?? '',
      provider: json['provider'] != null
          ? Provider.fromJson(json['provider'])
          : null,
      scheduledAt: DateTime.parse(json['scheduled_at']),
      scheduledEnd: DateTime.parse(json['scheduled_end']),
      status: _parseStatus(json['status']),
      serviceType: json['service_type'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      meetingLink: json['meeting_link'],
      notes: json['notes'],
      cancellationReason: json['cancellation_reason'],
      joinedWaitingRoomAt: json['joined_waiting_room_at'] != null
          ? DateTime.parse(json['joined_waiting_room_at'])
          : null,
      sessionStartedAt: json['session_started_at'] != null
          ? DateTime.parse(json['session_started_at'])
          : null,
      sessionEndedAt: json['session_ended_at'] != null
          ? DateTime.parse(json['session_ended_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'provider_id': providerId,
      'provider': provider?.toJson(),
      'scheduled_at': scheduledAt.toIso8601String(),
      'scheduled_end': scheduledEnd.toIso8601String(),
      'status': status.name,
      'service_type': serviceType,
      'price': price,
      'meeting_link': meetingLink,
      'notes': notes,
      'cancellation_reason': cancellationReason,
      'joined_waiting_room_at': joinedWaitingRoomAt?.toIso8601String(),
      'session_started_at': sessionStartedAt?.toIso8601String(),
      'session_ended_at': sessionEndedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static AppointmentStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'booked':
        return AppointmentStatus.booked;
      case 'confirmed':
        return AppointmentStatus.confirmed;
      case 'in_waiting_room':
      case 'inwaitingroom':
        return AppointmentStatus.inWaitingRoom;
      case 'in_session':
      case 'insession':
        return AppointmentStatus.inSession;
      case 'completed':
        return AppointmentStatus.completed;
      case 'cancelled':
        return AppointmentStatus.cancelled;
      case 'no_show':
      case 'noshow':
        return AppointmentStatus.noShow;
      default:
        return AppointmentStatus.booked;
    }
  }

  bool get canJoinWaitingRoom {
    final now = DateTime.now();
    final thirtyMinutesBefore = scheduledAt.subtract(const Duration(minutes: 30));
    return now.isAfter(thirtyMinutesBefore) &&
        now.isBefore(scheduledEnd) &&
        (status == AppointmentStatus.confirmed ||
            status == AppointmentStatus.booked);
  }

  bool get isUpcoming {
    return scheduledAt.isAfter(DateTime.now()) &&
        (status == AppointmentStatus.booked ||
            status == AppointmentStatus.confirmed);
  }

  bool get isPast {
    return status == AppointmentStatus.completed ||
        status == AppointmentStatus.cancelled ||
        status == AppointmentStatus.noShow ||
        (scheduledEnd.isBefore(DateTime.now()) &&
            status != AppointmentStatus.inSession);
  }

  Appointment copyWith({
    String? id,
    String? clientId,
    String? providerId,
    Provider? provider,
    DateTime? scheduledAt,
    DateTime? scheduledEnd,
    AppointmentStatus? status,
    String? serviceType,
    double? price,
    String? meetingLink,
    String? notes,
    String? cancellationReason,
    DateTime? joinedWaitingRoomAt,
    DateTime? sessionStartedAt,
    DateTime? sessionEndedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      providerId: providerId ?? this.providerId,
      provider: provider ?? this.provider,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      scheduledEnd: scheduledEnd ?? this.scheduledEnd,
      status: status ?? this.status,
      serviceType: serviceType ?? this.serviceType,
      price: price ?? this.price,
      meetingLink: meetingLink ?? this.meetingLink,
      notes: notes ?? this.notes,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      joinedWaitingRoomAt: joinedWaitingRoomAt ?? this.joinedWaitingRoomAt,
      sessionStartedAt: sessionStartedAt ?? this.sessionStartedAt,
      sessionEndedAt: sessionEndedAt ?? this.sessionEndedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
