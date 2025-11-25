enum TaskStatus {
  pending,
  inProgress,
  completed,
  overdue,
}

class Task {
  final String id;
  final String clientId;
  final String providerId;
  final String? providerName;
  final String title;
  final String description;
  final DateTime? dueDate;
  final TaskStatus status;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Task({
    required this.id,
    required this.clientId,
    required this.providerId,
    this.providerName,
    required this.title,
    required this.description,
    this.dueDate,
    required this.status,
    this.completedAt,
    required this.createdAt,
    this.updatedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      clientId: json['client_id'] ?? '',
      providerId: json['provider_id'] ?? '',
      providerName: json['provider_name'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      status: _parseTaskStatus(json['status']),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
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
      'provider_name': providerName,
      'title': title,
      'description': description,
      'due_date': dueDate?.toIso8601String(),
      'status': status.name,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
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

  Task copyWith({
    String? id,
    String? clientId,
    String? providerId,
    String? providerName,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? completedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum DocumentType {
  pdf,
  image,
  document,
  other,
}

class Document {
  final String id;
  final String clientId;
  final String fileName;
  final String fileUrl;
  final DocumentType type;
  final int fileSize; // in bytes
  final String? description;
  final bool isSharedWithProvider;
  final DateTime uploadedAt;
  final DateTime? updatedAt;

  Document({
    required this.id,
    required this.clientId,
    required this.fileName,
    required this.fileUrl,
    required this.type,
    required this.fileSize,
    this.description,
    this.isSharedWithProvider = false,
    required this.uploadedAt,
    this.updatedAt,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] ?? '',
      clientId: json['client_id'] ?? '',
      fileName: json['file_name'] ?? '',
      fileUrl: json['file_url'] ?? '',
      type: _parseDocumentType(json['type']),
      fileSize: json['file_size'] ?? 0,
      description: json['description'],
      isSharedWithProvider: json['is_shared_with_provider'] ?? false,
      uploadedAt: DateTime.parse(json['uploaded_at']),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'file_name': fileName,
      'file_url': fileUrl,
      'type': type.name,
      'file_size': fileSize,
      'description': description,
      'is_shared_with_provider': isSharedWithProvider,
      'uploaded_at': uploadedAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static DocumentType _parseDocumentType(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return DocumentType.pdf;
      case 'image':
      case 'jpg':
      case 'jpeg':
      case 'png':
        return DocumentType.image;
      case 'document':
      case 'doc':
      case 'docx':
        return DocumentType.document;
      default:
        return DocumentType.other;
    }
  }

  String get fileSizeFormatted {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
