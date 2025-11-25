import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/models/appointment.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/auth_service.dart';

class AppointmentProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  List<Appointment> _appointments = [];
  Appointment? _nextAppointment;
  bool _isLoading = false;
  String? _error;

  StreamSubscription? _appointmentsSubscription;
  StreamSubscription? _nextAppointmentSubscription;

  List<Appointment> get appointments => _appointments;
  Appointment? get nextAppointment => _nextAppointment;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasUpcomingAppointment => _nextAppointment != null;

  // Initialize and start listening to appointments
  void initialize() {
    final userId = _authService.currentUser?.id;
    if (userId == null) return;

    _startListeningToAppointments(userId);
  }

  void _startListeningToAppointments(String userId) {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Listen to upcoming appointments
    _appointmentsSubscription?.cancel();
    _appointmentsSubscription = _firestoreService
        .getUpcomingAppointmentsStream(userId)
        .listen(
      (appointments) {
        _appointments = appointments;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Failed to load appointments: $e';
        _isLoading = false;
        notifyListeners();
      },
    );

    // Listen to next appointment specifically
    _nextAppointmentSubscription?.cancel();
    _nextAppointmentSubscription = _firestoreService
        .getNextAppointmentStream(userId)
        .listen(
      (appointment) {
        _nextAppointment = appointment;
        notifyListeners();
      },
      onError: (e) {
        // Don't overwrite main error if this fails
        debugPrint('Failed to get next appointment: $e');
      },
    );
  }

  // Refresh appointments
  Future<void> refresh() async {
    final userId = _authService.currentUser?.id;
    if (userId == null) return;

    _startListeningToAppointments(userId);
  }

  // Join waiting room for an appointment
  Future<void> joinWaitingRoom(String appointmentId) async {
    try {
      await _firestoreService.joinWaitingRoom(appointmentId);
    } catch (e) {
      _error = 'Failed to join waiting room: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Leave waiting room
  Future<void> leaveWaitingRoom(String appointmentId) async {
    try {
      await _firestoreService.leaveWaitingRoom(appointmentId);
    } catch (e) {
      _error = 'Failed to leave waiting room: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Get a specific appointment
  Future<Appointment?> getAppointment(String appointmentId) async {
    try {
      return await _firestoreService.getAppointment(appointmentId);
    } catch (e) {
      _error = 'Failed to get appointment: $e';
      notifyListeners();
      return null;
    }
  }

  // Listen to a specific appointment's status
  Stream<Appointment?> getAppointmentStream(String appointmentId) {
    return _firestoreService.getAppointmentStream(appointmentId);
  }

  // Cancel an appointment
  Future<void> cancelAppointment(String appointmentId, String reason) async {
    try {
      await _firestoreService.updateAppointmentStatus(
        appointmentId,
        AppointmentStatus.cancelled,
      );
    } catch (e) {
      _error = 'Failed to cancel appointment: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Get upcoming appointments (not real-time, one-time fetch)
  List<Appointment> getUpcomingAppointments() {
    return _appointments
        .where((apt) =>
            apt.scheduledAt.isAfter(DateTime.now()) &&
            apt.status != AppointmentStatus.cancelled &&
            apt.status != AppointmentStatus.completed)
        .toList();
  }

  // Get today's appointments
  List<Appointment> getTodaysAppointments() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _appointments
        .where((apt) =>
            apt.scheduledAt.isAfter(startOfDay) &&
            apt.scheduledAt.isBefore(endOfDay) &&
            apt.status != AppointmentStatus.cancelled)
        .toList();
  }

  // Check if can join waiting room
  bool canJoinWaitingRoom(Appointment appointment) {
    return appointment.canJoinWaitingRoom;
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _appointmentsSubscription?.cancel();
    _nextAppointmentSubscription?.cancel();
    super.dispose();
  }
}
