import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/models/appointment.dart';
import '../../../../core/services/firestore_service.dart';

enum WaitingRoomStatus {
  loading,
  waiting,
  providerReady,
  inSession,
  error,
}

class WaitingRoomProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  Appointment? _appointment;
  WaitingRoomStatus _status = WaitingRoomStatus.loading;
  String? _error;
  DateTime? _joinedAt;
  int _waitingTimeSeconds = 0;

  StreamSubscription? _appointmentSubscription;
  Timer? _waitingTimer;

  Appointment? get appointment => _appointment;
  WaitingRoomStatus get status => _status;
  String? get error => _error;
  DateTime? get joinedAt => _joinedAt;
  int get waitingTimeSeconds => _waitingTimeSeconds;

  String get waitingTimeFormatted {
    final minutes = _waitingTimeSeconds ~/ 60;
    final seconds = _waitingTimeSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Join waiting room
  Future<void> joinWaitingRoom(String appointmentId) async {
    _status = WaitingRoomStatus.loading;
    _error = null;
    notifyListeners();

    try {
      // Get appointment details first
      _appointment = await _firestoreService.getAppointment(appointmentId);

      if (_appointment == null) {
        _status = WaitingRoomStatus.error;
        _error = 'Appointment not found';
        notifyListeners();
        return;
      }

      // Update Firestore to mark as in waiting room
      await _firestoreService.joinWaitingRoom(appointmentId);

      _joinedAt = DateTime.now();
      _status = WaitingRoomStatus.waiting;
      notifyListeners();

      // Start waiting timer
      _startWaitingTimer();

      // Listen to appointment status changes
      _startListeningToAppointment(appointmentId);
    } catch (e) {
      _status = WaitingRoomStatus.error;
      _error = 'Failed to join waiting room: $e';
      notifyListeners();
    }
  }

  void _startWaitingTimer() {
    _waitingTimer?.cancel();
    _waitingTimeSeconds = 0;

    _waitingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _waitingTimeSeconds++;
      notifyListeners();
    });
  }

  void _startListeningToAppointment(String appointmentId) {
    _appointmentSubscription?.cancel();
    _appointmentSubscription = _firestoreService
        .getAppointmentStream(appointmentId)
        .listen(
      (appointment) {
        if (appointment == null) return;

        _appointment = appointment;

        // Check appointment status
        switch (appointment.status) {
          case AppointmentStatus.inSession:
            _status = WaitingRoomStatus.inSession;
            _waitingTimer?.cancel();
            break;
          case AppointmentStatus.completed:
          case AppointmentStatus.cancelled:
          case AppointmentStatus.noShow:
            _status = WaitingRoomStatus.error;
            _error = 'Session has ended';
            _waitingTimer?.cancel();
            break;
          default:
            // Check if provider is ready (can be indicated by a custom field)
            // For now, we'll just stay in waiting status
            break;
        }

        notifyListeners();
      },
      onError: (e) {
        _status = WaitingRoomStatus.error;
        _error = 'Connection lost: $e';
        notifyListeners();
      },
    );
  }

  // Leave waiting room
  Future<void> leaveWaitingRoom() async {
    if (_appointment == null) return;

    try {
      await _firestoreService.leaveWaitingRoom(_appointment!.id);
      _cleanup();
    } catch (e) {
      _error = 'Failed to leave waiting room: $e';
      notifyListeners();
    }
  }

  void _cleanup() {
    _appointmentSubscription?.cancel();
    _waitingTimer?.cancel();
    _appointment = null;
    _status = WaitingRoomStatus.loading;
    _joinedAt = null;
    _waitingTimeSeconds = 0;
    _error = null;
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _appointmentSubscription?.cancel();
    _waitingTimer?.cancel();
    super.dispose();
  }
}
