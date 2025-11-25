import 'package:cloud_firestore/cloud_firestore.dart';

class Conversation {
  final String id;
  final String clientId;
  final String therapistId;
  final String clientName;
  final String? clientImageUrl;
  final String therapistName;
  final String? therapistImageUrl;
  final Map<String, dynamic>? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCountClient;
  final int unreadCountTherapist;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Conversation({
    required this.id,
    required this.clientId,
    required this.therapistId,
    required this.clientName,
    this.clientImageUrl,
    required this.therapistName,
    this.therapistImageUrl,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCountClient = 0,
    this.unreadCountTherapist = 0,
    required this.createdAt,
    this.updatedAt,
  });

  factory Conversation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Conversation(
      id: doc.id,
      clientId: data['client_id'] ?? '',
      therapistId: data['therapist_id'] ?? '',
      clientName: data['client_name'] ?? '',
      clientImageUrl: data['client_image_url'],
      therapistName: data['therapist_name'] ?? '',
      therapistImageUrl: data['therapist_image_url'],
      lastMessage: data['last_message'],
      lastMessageAt: data['last_message_at'] != null
          ? (data['last_message_at'] as Timestamp).toDate()
          : null,
      unreadCountClient: data['unread_count_client'] ?? 0,
      unreadCountTherapist: data['unread_count_therapist'] ?? 0,
      createdAt: data['created_at'] != null
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updated_at'] != null
          ? (data['updated_at'] as Timestamp).toDate()
          : null,
    );
  }

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] ?? '',
      clientId: json['client_id'] ?? '',
      therapistId: json['therapist_id'] ?? '',
      clientName: json['client_name'] ?? '',
      clientImageUrl: json['client_image_url'],
      therapistName: json['therapist_name'] ?? '',
      therapistImageUrl: json['therapist_image_url'],
      lastMessage: json['last_message'],
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'])
          : null,
      unreadCountClient: json['unread_count_client'] ?? 0,
      unreadCountTherapist: json['unread_count_therapist'] ?? 0,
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
      'therapist_id': therapistId,
      'client_name': clientName,
      'client_image_url': clientImageUrl,
      'therapist_name': therapistName,
      'therapist_image_url': therapistImageUrl,
      'last_message': lastMessage,
      'last_message_at': lastMessageAt?.toIso8601String(),
      'unread_count_client': unreadCountClient,
      'unread_count_therapist': unreadCountTherapist,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class Message {
  final String id;
  final String senderId;
  final String senderRole; // 'client' or 'therapist'
  final String? content;
  final MessageType type;
  final String? attachmentUrl;
  final String? attachmentName;
  final int? attachmentSize;
  final int? duration; // For voice notes in seconds
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.senderId,
    required this.senderRole,
    this.content,
    this.type = MessageType.text,
    this.attachmentUrl,
    this.attachmentName,
    this.attachmentSize,
    this.duration,
    this.isRead = false,
    this.readAt,
    required this.createdAt,
  });

  factory Message.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Message(
      id: doc.id,
      senderId: data['sender_id'] ?? '',
      senderRole: data['sender_role'] ?? 'client',
      content: data['content'],
      type: MessageType.fromString(data['type'] ?? 'text'),
      attachmentUrl: data['attachment_url'],
      attachmentName: data['attachment_name'],
      attachmentSize: data['attachment_size'],
      duration: data['duration'],
      isRead: data['is_read'] ?? false,
      readAt: data['read_at'] != null
          ? (data['read_at'] as Timestamp).toDate()
          : null,
      createdAt: data['created_at'] != null
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? '',
      senderId: json['sender_id'] ?? '',
      senderRole: json['sender_role'] ?? 'client',
      content: json['content'],
      type: MessageType.fromString(json['type'] ?? 'text'),
      attachmentUrl: json['attachment_url'],
      attachmentName: json['attachment_name'],
      attachmentSize: json['attachment_size'],
      duration: json['duration'],
      isRead: json['is_read'] ?? false,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'sender_role': senderRole,
      'content': content,
      'type': type.value,
      'attachment_url': attachmentUrl,
      'attachment_name': attachmentName,
      'attachment_size': attachmentSize,
      'duration': duration,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  Message copyWith({
    String? id,
    String? senderId,
    String? senderRole,
    String? content,
    MessageType? type,
    String? attachmentUrl,
    String? attachmentName,
    int? attachmentSize,
    int? duration,
    bool? isRead,
    DateTime? readAt,
    DateTime? createdAt,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderRole: senderRole ?? this.senderRole,
      content: content ?? this.content,
      type: type ?? this.type,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentName: attachmentName ?? this.attachmentName,
      attachmentSize: attachmentSize ?? this.attachmentSize,
      duration: duration ?? this.duration,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

enum MessageType {
  text,
  image,
  document,
  voiceNote;

  String get value {
    switch (this) {
      case MessageType.text:
        return 'text';
      case MessageType.image:
        return 'image';
      case MessageType.document:
        return 'document';
      case MessageType.voiceNote:
        return 'voice_note';
    }
  }

  static MessageType fromString(String value) {
    switch (value) {
      case 'text':
        return MessageType.text;
      case 'image':
        return MessageType.image;
      case 'document':
        return MessageType.document;
      case 'voice_note':
        return MessageType.voiceNote;
      default:
        return MessageType.text;
    }
  }
}
