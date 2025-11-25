import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/services/firestore_service.dart';
import '../../../../core/services/auth_service.dart';

class DashboardProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  String? _firstName;
  bool _isLoading = false;
  String? _error;

  StreamSubscription? _userSubscription;

  String? get firstName => _firstName;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize dashboard data
  Future<void> initialize() async {
    final userId = _authService.currentUser?.id;
    if (userId == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get user's first name
      _firstName = await _firestoreService.getUserFirstName(userId);

      // Also start listening to user changes
      _userSubscription?.cancel();
      _userSubscription = _firestoreService.getUserStream(userId).listen(
        (userData) {
          if (userData != null) {
            final fullName = userData['full_name'] as String?;
            if (fullName != null && fullName.isNotEmpty) {
              _firstName = fullName.split(' ').first;
              notifyListeners();
            }
          }
        },
        onError: (e) {
          debugPrint('Failed to listen to user: $e');
        },
      );

      _isLoading = false;
      _error = null;
    } catch (e) {
      _error = 'Failed to load dashboard: $e';
      _isLoading = false;
    }

    notifyListeners();
  }

  // Refresh all dashboard data
  Future<void> refresh() async {
    await initialize();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
