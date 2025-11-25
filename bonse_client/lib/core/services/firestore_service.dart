import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment.dart';
import '../models/task_document.dart';
import '../models/wellness_content.dart';
import '../models/session_summary.dart';
import '../../shared/providers/provider.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _appointments => _firestore.collection('appointments');
  CollectionReference get _users => _firestore.collection('users');
  CollectionReference get _providers => _firestore.collection('providers');
  CollectionReference get _wellnessContent => _firestore.collection('wellness_content');
  CollectionReference get _sessionSummaries => _firestore.collection('session_summaries');
  CollectionReference get _tasks => _firestore.collection('tasks');
  CollectionReference get _documents => _firestore.collection('documents');

  // ============ APPOINTMENTS ============

  // Get upcoming appointments for a client (real-time stream)
  Stream<List<Appointment>> getUpcomingAppointmentsStream(String clientId) {
    return _appointments
        .where('client_id', isEqualTo: clientId)
        .where('scheduled_at', isGreaterThan: DateTime.now().toIso8601String())
        .orderBy('scheduled_at')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromJson({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }))
            .where((apt) =>
                apt.status != AppointmentStatus.cancelled &&
                apt.status != AppointmentStatus.completed &&
                apt.status != AppointmentStatus.noShow)
            .toList());
  }

  // Get next upcoming appointment (real-time stream)
  Stream<Appointment?> getNextAppointmentStream(String clientId) {
    return getUpcomingAppointmentsStream(clientId)
        .map((appointments) => appointments.isNotEmpty ? appointments.first : null);
  }

  // Get past appointments for a client
  Stream<List<Appointment>> getPastAppointmentsStream(String clientId) {
    return _appointments
        .where('client_id', isEqualTo: clientId)
        .where('status', whereIn: ['completed', 'cancelled', 'no_show'])
        .orderBy('scheduled_at', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Appointment.fromJson({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }))
            .toList());
  }

  // Get single appointment
  Future<Appointment?> getAppointment(String appointmentId) async {
    final doc = await _appointments.doc(appointmentId).get();
    if (!doc.exists) return null;
    return Appointment.fromJson({
      ...doc.data() as Map<String, dynamic>,
      'id': doc.id,
    });
  }

  // Update appointment status
  Future<void> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status, {
    DateTime? joinedWaitingRoomAt,
    DateTime? sessionStartedAt,
    DateTime? sessionEndedAt,
  }) async {
    final updates = <String, dynamic>{
      'status': status.name,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (joinedWaitingRoomAt != null) {
      updates['joined_waiting_room_at'] = joinedWaitingRoomAt.toIso8601String();
    }
    if (sessionStartedAt != null) {
      updates['session_started_at'] = sessionStartedAt.toIso8601String();
    }
    if (sessionEndedAt != null) {
      updates['session_ended_at'] = sessionEndedAt.toIso8601String();
    }

    await _appointments.doc(appointmentId).update(updates);
  }

  // Join waiting room
  Future<void> joinWaitingRoom(String appointmentId) async {
    await updateAppointmentStatus(
      appointmentId,
      AppointmentStatus.inWaitingRoom,
      joinedWaitingRoomAt: DateTime.now(),
    );
  }

  // Leave waiting room
  Future<void> leaveWaitingRoom(String appointmentId) async {
    await updateAppointmentStatus(appointmentId, AppointmentStatus.confirmed);
  }

  // Listen to appointment status changes
  Stream<Appointment?> getAppointmentStream(String appointmentId) {
    return _appointments.doc(appointmentId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Appointment.fromJson({
        ...doc.data() as Map<String, dynamic>,
        'id': doc.id,
      });
    });
  }

  // ============ PROVIDERS ============

  // Get provider details
  Future<Provider?> getProvider(String providerId) async {
    final doc = await _providers.doc(providerId).get();
    if (!doc.exists) return null;
    return Provider.fromJson({
      ...doc.data() as Map<String, dynamic>,
      'id': doc.id,
    });
  }

  // Get all providers
  Stream<List<Provider>> getProvidersStream() {
    return _providers
        .where('is_available', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Provider.fromJson({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }))
            .toList());
  }

  // ============ WELLNESS CONTENT ============

  // Get wellness content (latest/random)
  Future<List<WellnessContent>> getWellnessContent({int limit = 5}) async {
    final snapshot = await _wellnessContent
        .orderBy('created_at', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => WellnessContent.fromJson({
              ...doc.data() as Map<String, dynamic>,
              'id': doc.id,
            }))
        .toList();
  }

  // Get wellness content by category
  Future<List<WellnessContent>> getWellnessContentByCategory(
    String category, {
    int limit = 5,
  }) async {
    final snapshot = await _wellnessContent
        .where('category', isEqualTo: category)
        .orderBy('created_at', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => WellnessContent.fromJson({
              ...doc.data() as Map<String, dynamic>,
              'id': doc.id,
            }))
        .toList();
  }

  // Get single wellness content
  Future<WellnessContent?> getWellnessContentById(String contentId) async {
    final doc = await _wellnessContent.doc(contentId).get();
    if (!doc.exists) return null;
    return WellnessContent.fromJson({
      ...doc.data() as Map<String, dynamic>,
      'id': doc.id,
    });
  }

  // ============ SESSION SUMMARIES ============

  // Get session summaries for a client
  Stream<List<SessionSummary>> getSessionSummariesStream(String clientId) {
    return _sessionSummaries
        .where('client_id', isEqualTo: clientId)
        .orderBy('date', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SessionSummary.fromJson({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }))
            .toList());
  }

  // Get latest session summary
  Stream<SessionSummary?> getLatestSessionSummaryStream(String clientId) {
    return getSessionSummariesStream(clientId)
        .map((summaries) => summaries.isNotEmpty ? summaries.first : null);
  }

  // Get session summary by appointment ID
  Future<SessionSummary?> getSessionSummaryByAppointment(
      String appointmentId) async {
    final snapshot = await _sessionSummaries
        .where('appointment_id', isEqualTo: appointmentId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return SessionSummary.fromJson({
      ...snapshot.docs.first.data() as Map<String, dynamic>,
      'id': snapshot.docs.first.id,
    });
  }

  // Get single session summary
  Future<SessionSummary?> getSessionSummary(String summaryId) async {
    final doc = await _sessionSummaries.doc(summaryId).get();
    if (!doc.exists) return null;
    return SessionSummary.fromJson({
      ...doc.data() as Map<String, dynamic>,
      'id': doc.id,
    });
  }

  // ============ TASKS ============

  // Get tasks for a client
  Stream<List<Task>> getTasksStream(String clientId) {
    return _tasks
        .where('client_id', isEqualTo: clientId)
        .orderBy('due_date')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Task.fromJson({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }))
            .toList());
  }

  // Get pending tasks
  Stream<List<Task>> getPendingTasksStream(String clientId) {
    return getTasksStream(clientId).map((tasks) => tasks
        .where((task) =>
            task.status == TaskStatus.pending ||
            task.status == TaskStatus.inProgress)
        .toList());
  }

  // Get urgent tasks (due soon)
  Stream<List<Task>> getUrgentTasksStream(String clientId, {int limit = 3}) {
    return getPendingTasksStream(clientId).map((tasks) {
      tasks.sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });
      return tasks.take(limit).toList();
    });
  }

  // Mark task as complete
  Future<void> completeTask(String taskId) async {
    await _tasks.doc(taskId).update({
      'status': TaskStatus.completed.name,
      'completed_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  // Update task status
  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    final updates = <String, dynamic>{
      'status': status.name,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (status == TaskStatus.completed) {
      updates['completed_at'] = DateTime.now().toIso8601String();
    }

    await _tasks.doc(taskId).update(updates);
  }

  // ============ DOCUMENTS ============

  // Get documents for a client
  Stream<List<Document>> getDocumentsStream(String clientId) {
    return _documents
        .where('client_id', isEqualTo: clientId)
        .orderBy('uploaded_at', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Document.fromJson({
                  ...doc.data() as Map<String, dynamic>,
                  'id': doc.id,
                }))
            .toList());
  }

  // ============ USER ============

  // Get user's first name
  Future<String?> getUserFirstName(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;

    final data = doc.data() as Map<String, dynamic>?;
    final fullName = data?['full_name'] as String?;

    if (fullName == null || fullName.isEmpty) return null;
    return fullName.split(' ').first;
  }

  // Stream user data
  Stream<Map<String, dynamic>?> getUserStream(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return doc.data() as Map<String, dynamic>?;
    });
  }
}
