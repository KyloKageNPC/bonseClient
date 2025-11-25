import 'package:flutter/foundation.dart';
import '../../../../core/models/wellness_content.dart';
import '../../../../core/services/firestore_service.dart';

class WellnessProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<WellnessContent> _content = [];
  bool _isLoading = false;
  String? _error;

  List<WellnessContent> get content => _content;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasContent => _content.isNotEmpty;

  // Load wellness content
  Future<void> loadContent({int limit = 5}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _content = await _firestoreService.getWellnessContent(limit: limit);
      _isLoading = false;
      _error = null;
    } catch (e) {
      _error = 'Failed to load wellness content: $e';
      _isLoading = false;
    }

    notifyListeners();
  }

  // Load content by category
  Future<void> loadContentByCategory(String category, {int limit = 5}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _content = await _firestoreService.getWellnessContentByCategory(
        category,
        limit: limit,
      );
      _isLoading = false;
      _error = null;
    } catch (e) {
      _error = 'Failed to load wellness content: $e';
      _isLoading = false;
    }

    notifyListeners();
  }

  // Get content by ID
  Future<WellnessContent?> getContentById(String contentId) async {
    try {
      return await _firestoreService.getWellnessContentById(contentId);
    } catch (e) {
      _error = 'Failed to get content: $e';
      notifyListeners();
      return null;
    }
  }

  // Refresh content
  Future<void> refresh() async {
    await loadContent();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
