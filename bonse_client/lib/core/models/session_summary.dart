import 'task_document.dart';

class SessionSummary {
  final String id;
  final String appointmentId;
  final String clientId;
  final String providerId;
  final String? providerName;
  final DateTime date;
  final List<SessionTask> tasks;
  final String? notesSummary;
  final List<SessionDocument> documents;
  final int? sessionDurationMinutes;
  final String? mood;
  final List<String>? topicsDiscussed;
  final String? nextSteps;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SessionSummary({
    required this.id,
    required this.appointmentId,
    required this.clientId,
    required this.providerId,
    this.providerName,
    required this.date,
    required this.tasks,
    this.notesSummary,
    required this.documents,
    this.sessionDurationMinutes,
    this.mood,
    this.topicsDiscussed,
    this.nextSteps,
    required this.createdAt,
    this.updatedAt,
  });

  factory SessionSummary.fromJson(Map<String, dynamic> json) {
    return SessionSummary(
      id: json['id'] ?? '',
      appointmentId: json['appointment_id'] ?? '',
      clientId: json['client_id'] ?? '',
      providerId: json['provider_id'] ?? '',
      providerName: json['provider_name'],
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      tasks: (json['tasks'] as List<dynamic>?)
              ?.map((task) => SessionTask.fromJson(task))
              .toList() ??
          [],
      notesSummary: json['notes_summary'],
      documents: (json['documents'] as List<dynamic>?)
              ?.map((doc) => SessionDocument.fromJson(doc))
              .toList() ??
          [],
      sessionDurationMinutes: json['session_duration_minutes'],
      mood: json['mood'],
      topicsDiscussed: (json['topics_discussed'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      nextSteps: json['next_steps'],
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
      'appointment_id': appointmentId,
      'client_id': clientId,
      'provider_id': providerId,
      'provider_name': providerName,
      'date': date.toIso8601String(),
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'notes_summary': notesSummary,
      'documents': documents.map((doc) => doc.toJson()).toList(),
      'session_duration_minutes': sessionDurationMinutes,
      'mood': mood,
      'topics_discussed': topicsDiscussed,
      'next_steps': nextSteps,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  int get pendingTaskCount =>
      tasks.where((task) => task.status != TaskStatus.completed).length;

  int get completedTaskCount =>
      tasks.where((task) => task.status == TaskStatus.completed).length;

  SessionSummary copyWith({
    String? id,
    String? appointmentId,
    String? clientId,
    String? providerId,
    String? providerName,
    DateTime? date,
    List<SessionTask>? tasks,
    String? notesSummary,
    List<SessionDocument>? documents,
    int? sessionDurationMinutes,
    String? mood,
    List<String>? topicsDiscussed,
    String? nextSteps,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SessionSummary(
      id: id ?? this.id,
      appointmentId: appointmentId ?? this.appointmentId,
      clientId: clientId ?? this.clientId,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      date: date ?? this.date,
      tasks: tasks ?? this.tasks,
      notesSummary: notesSummary ?? this.notesSummary,
      documents: documents ?? this.documents,
      sessionDurationMinutes: sessionDurationMinutes ?? this.sessionDurationMinutes,
      mood: mood ?? this.mood,
      topicsDiscussed: topicsDiscussed ?? this.topicsDiscussed,
      nextSteps: nextSteps ?? this.nextSteps,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Simplified task model for session summaries
class SessionTask {
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final TaskStatus status;

  SessionTask({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    required this.status,
  });

  factory SessionTask.fromJson(Map<String, dynamic> json) {
    return SessionTask(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'])
          : null,
      status: _parseTaskStatus(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate?.toIso8601String(),
      'status': status.name,
    };
  }

  static TaskStatus _parseTaskStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return TaskStatus.pending;
      case 'in_progress':
      case 'inprogress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      case 'overdue':
        return TaskStatus.overdue;
      default:
        return TaskStatus.pending;
    }
  }

  bool get isOverdue {
    if (dueDate == null || status == TaskStatus.completed) return false;
    return DateTime.now().isAfter(dueDate!);
  }
}

// Simplified document model for session summaries
class SessionDocument {
  final String id;
  final String fileName;
  final String fileUrl;
  final String type;

  SessionDocument({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.type,
  });

  factory SessionDocument.fromJson(Map<String, dynamic> json) {
    return SessionDocument(
      id: json['id'] ?? '',
      fileName: json['file_name'] ?? '',
      fileUrl: json['file_url'] ?? '',
      type: json['type'] ?? 'other',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file_name': fileName,
      'file_url': fileUrl,
      'type': type,
    };
  }
}
