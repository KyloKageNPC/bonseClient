import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/models/session_summary.dart';
import '../../../../core/models/task_document.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/auth_service.dart';

class SessionProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  List<SessionSummary> _sessionSummaries = [];
  SessionSummary? _latestSummary;
  List<Task> _pendingTasks = [];
  List<Task> _urgentTasks = [];
  bool _isLoading = false;
  String? _error;

  StreamSubscription? _sessionsSubscription;
  StreamSubscription? _latestSessionSubscription;
  StreamSubscription? _tasksSubscription;
  StreamSubscription? _urgentTasksSubscription;

  List<SessionSummary> get sessionSummaries => _sessionSummaries;
  SessionSummary? get latestSummary => _latestSummary;
  List<Task> get pendingTasks => _pendingTasks;
  List<Task> get urgentTasks => _urgentTasks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get pendingTaskCount => _pendingTasks.length;
  bool get hasLatestSession => _latestSummary != null;
  bool get hasPendingTasks => _pendingTasks.isNotEmpty;

  // Initialize and start listening
  void initialize() {
    final userId = _authService.currentUser?.id;
    if (userId == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    // Listen to session summaries
    _sessionsSubscription?.cancel();
    _sessionsSubscription = _firestoreService
        .getSessionSummariesStream(userId)
        .listen(
      (summaries) {
        _sessionSummaries = summaries;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Failed to load session summaries: $e');
      },
    );

    // Listen to latest session
    _latestSessionSubscription?.cancel();
    _latestSessionSubscription = _firestoreService
        .getLatestSessionSummaryStream(userId)
        .listen(
      (summary) {
        _latestSummary = summary;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Failed to load session: $e';
        _isLoading = false;
        notifyListeners();
      },
    );

    // Listen to pending tasks
    _tasksSubscription?.cancel();
    _tasksSubscription = _firestoreService
        .getPendingTasksStream(userId)
        .listen(
      (tasks) {
        _pendingTasks = tasks;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Failed to load tasks: $e');
      },
    );

    // Listen to urgent tasks
    _urgentTasksSubscription?.cancel();
    _urgentTasksSubscription = _firestoreService
        .getUrgentTasksStream(userId)
        .listen(
      (tasks) {
        _urgentTasks = tasks;
        notifyListeners();
      },
      onError: (e) {
        debugPrint('Failed to load urgent tasks: $e');
      },
    );
  }

  // Get session summary by ID
  Future<SessionSummary?> getSessionSummary(String summaryId) async {
    try {
      return await _firestoreService.getSessionSummary(summaryId);
    } catch (e) {
      _error = 'Failed to get session: $e';
      notifyListeners();
      return null;
    }
  }

  // Mark task as complete
  Future<void> completeTask(String taskId) async {
    try {
      await _firestoreService.completeTask(taskId);
    } catch (e) {
      _error = 'Failed to complete task: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Refresh all data
  Future<void> refresh() async {
    initialize();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sessionsSubscription?.cancel();
    _latestSessionSubscription?.cancel();
    _tasksSubscription?.cancel();
    _urgentTasksSubscription?.cancel();
    super.dispose();
  }
}
