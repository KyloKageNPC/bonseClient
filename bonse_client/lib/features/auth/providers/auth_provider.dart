import 'package:flutter/foundation.dart';
import '../../../core/models/user.dart';
import '../../../core/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<void> loadUser() async {
    _isLoading = true;
    notifyListeners();
    
    _user = await _authService.getCurrentUser();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }

  Future<void> updateUser(User user) async {
    _user = user;
    notifyListeners();
  }
}
