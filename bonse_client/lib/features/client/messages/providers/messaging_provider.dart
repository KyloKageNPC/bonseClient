import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/models/message.dart';
import '../../../../core/services/messaging_service.dart';
import 'dart:io';

/// Provider for managing messaging state and operations
/// 
/// Handles:
/// - Conversation list
/// - Active conversation state
/// - Message streaming
/// - Sending messages (text, images, voice notes, documents)
/// - Typing indicators
/// - Read receipts
class MessagingProvider extends ChangeNotifier {
  final MessagingService _messagingService = MessagingService();

  // ==================== State Variables ====================

  // Conversations
  List<Conversation> _conversations = [];
  bool _isLoadingConversations = false;
  String? _conversationsError;
  StreamSubscription<List<Conversation>>? _conversationsSubscription;

  // Active conversation
  String? _activeConversationId;
  List<Message> _messages = [];
  bool _isLoadingMessages = false;
  String? _messagesError;
  StreamSubscription<List<Message>>? _messagesSubscription;

  // Typing indicators
  List<String> _typingUsers = [];
  StreamSubscription<List<String>>? _typingSubscription;
  Timer? _typingTimer;
  bool _isCurrentUserTyping = false;

  // Message sending state
  bool _isSendingMessage = false;
  String? _sendError;

  // ==================== Getters ====================

  List<Conversation> get conversations => _conversations;
  bool get isLoadingConversations => _isLoadingConversations;
  String? get conversationsError => _conversationsError;

  String? get activeConversationId => _activeConversationId;
  List<Message> get messages => _messages;
  bool get isLoadingMessages => _isLoadingMessages;
  String? get messagesError => _messagesError;

  List<String> get typingUsers => _typingUsers;
  bool get isCurrentUserTyping => _isCurrentUserTyping;

  bool get isSendingMessage => _isSendingMessage;
  String? get sendError => _sendError;

  Conversation? get activeConversation {
    if (_activeConversationId == null) return null;
    try {
      return _conversations.firstWhere((c) => c.id == _activeConversationId);
    } catch (e) {
      return null;
    }
  }

  // ==================== Conversation Management ====================

  /// Load conversations for current user
  void loadConversations(String userId) {
    _isLoadingConversations = true;
    _conversationsError = null;
    notifyListeners();

    // Cancel existing subscription
    _conversationsSubscription?.cancel();

    // Subscribe to conversation stream
    _conversationsSubscription = _messagingService
        .getConversationsStream(userId)
        .listen(
          (conversations) {
            _conversations = conversations;
            _isLoadingConversations = false;
            _conversationsError = null;
            notifyListeners();
          },
          onError: (error) {
            _isLoadingConversations = false;
            _conversationsError = 'Failed to load conversations: ${error.toString()}';
            notifyListeners();
          },
        );
  }

  /// Create or get existing conversation
  Future<Conversation?> createOrGetConversation({
    required String clientId,
    required String therapistId,
    required String clientName,
    required String therapistName,
    String? clientImageUrl,
    String? therapistImageUrl,
  }) async {
    try {
      final conversation = await _messagingService.createOrGetConversation(
        clientId: clientId,
        therapistId: therapistId,
        clientName: clientName,
        therapistName: therapistName,
        clientImageUrl: clientImageUrl,
        therapistImageUrl: therapistImageUrl,
      );
      
      // If not already in list, it will be added via stream
      return conversation;
    } catch (e) {
      _conversationsError = 'Failed to create conversation: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Mark conversation as read
  Future<void> markConversationAsRead(String conversationId, String userId) async {
    try {
      await _messagingService.markConversationAsRead(conversationId, userId);
    } catch (e) {
      debugPrint('Error marking conversation as read: $e');
    }
  }

  // ==================== Message Management ====================

  /// Set active conversation and load its messages
  void setActiveConversation(String conversationId, String currentUserId) {
    // If already active, do nothing
    if (_activeConversationId == conversationId) return;

    // Clean up previous conversation
    _messagesSubscription?.cancel();
    _typingSubscription?.cancel();
    _typingTimer?.cancel();

    // Reset state
    _activeConversationId = conversationId;
    _messages = [];
    _typingUsers = [];
    _isCurrentUserTyping = false;
    _isLoadingMessages = true;
    _messagesError = null;
    notifyListeners();

    // Load messages
    _messagesSubscription = _messagingService
        .getMessagesStream(conversationId)
        .listen(
          (messages) {
            _messages = messages;
            _isLoadingMessages = false;
            _messagesError = null;
            notifyListeners();
          },
          onError: (error) {
            _isLoadingMessages = false;
            _messagesError = 'Failed to load messages: ${error.toString()}';
            notifyListeners();
          },
        );

    // Load typing indicators
    _typingSubscription = _messagingService
        .getTypingStatusStream(conversationId, currentUserId)
        .listen(
          (typingUsers) {
            _typingUsers = typingUsers;
            notifyListeners();
          },
        );

    // Mark conversation as read
    markConversationAsRead(conversationId, currentUserId);
  }

  /// Clear active conversation
  void clearActiveConversation() {
    _messagesSubscription?.cancel();
    _typingSubscription?.cancel();
    _typingTimer?.cancel();

    _activeConversationId = null;
    _messages = [];
    _typingUsers = [];
    _isCurrentUserTyping = false;
    _isLoadingMessages = false;
    _messagesError = null;
    _sendError = null;

    notifyListeners();
  }

  // ==================== Sending Messages ====================

  /// Send a text message
  Future<bool> sendTextMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required String content,
  }) async {
    if (content.trim().isEmpty) return false;

    _isSendingMessage = true;
    _sendError = null;
    notifyListeners();

    try {
      await _messagingService.sendTextMessage(
        conversationId: conversationId,
        senderId: senderId,
        senderRole: senderRole,
        content: content.trim(),
      );

      _isSendingMessage = false;
      _sendError = null;
      notifyListeners();
      
      // Stop typing indicator
      setTypingStatus(conversationId, senderId, false);
      
      return true;
    } catch (e) {
      _isSendingMessage = false;
      _sendError = 'Failed to send message: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Send an image message
  Future<bool> sendImageMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required File imageFile,
    String? caption,
  }) async {
    _isSendingMessage = true;
    _sendError = null;
    notifyListeners();

    try {
      await _messagingService.sendImageMessage(
        conversationId: conversationId,
        senderId: senderId,
        senderRole: senderRole,
        imageFile: imageFile,
        caption: caption,
      );

      _isSendingMessage = false;
      _sendError = null;
      notifyListeners();
      return true;
    } catch (e) {
      _isSendingMessage = false;
      _sendError = 'Failed to send image: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Send a voice note message
  Future<bool> sendVoiceNoteMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required File audioFile,
    required int durationSeconds,
  }) async {
    _isSendingMessage = true;
    _sendError = null;
    notifyListeners();

    try {
      await _messagingService.sendVoiceNoteMessage(
        conversationId: conversationId,
        senderId: senderId,
        senderRole: senderRole,
        audioFile: audioFile,
        durationSeconds: durationSeconds,
      );

      _isSendingMessage = false;
      _sendError = null;
      notifyListeners();
      return true;
    } catch (e) {
      _isSendingMessage = false;
      _sendError = 'Failed to send voice note: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Send a document message
  Future<bool> sendDocumentMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required File documentFile,
    required String fileName,
  }) async {
    _isSendingMessage = true;
    _sendError = null;
    notifyListeners();

    try {
      await _messagingService.sendDocumentMessage(
        conversationId: conversationId,
        senderId: senderId,
        senderRole: senderRole,
        documentFile: documentFile,
        fileName: fileName,
      );

      _isSendingMessage = false;
      _sendError = null;
      notifyListeners();
      return true;
    } catch (e) {
      _isSendingMessage = false;
      _sendError = 'Failed to send document: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // ==================== Typing Indicators ====================

  /// Update typing status for current user
  void setTypingStatus(String conversationId, String userId, bool isTyping) {
    // Cancel existing timer
    _typingTimer?.cancel();

    // Update local state
    _isCurrentUserTyping = isTyping;
    notifyListeners();

    // Update Firebase
    _messagingService.updateTypingStatus(conversationId, userId, isTyping);

    // Auto-stop typing after 3 seconds if user stops typing
    if (isTyping) {
      _typingTimer = Timer(const Duration(seconds: 3), () {
        _isCurrentUserTyping = false;
        _messagingService.updateTypingStatus(conversationId, userId, false);
        notifyListeners();
      });
    }
  }

  // ==================== Read Receipts ====================

  /// Mark a specific message as read
  Future<void> markMessageAsRead(String conversationId, String messageId) async {
    try {
      await _messagingService.markMessageAsRead(conversationId, messageId);
    } catch (e) {
      debugPrint('Error marking message as read: $e');
    }
  }

  // ==================== Cleanup ====================

  @override
  void dispose() {
    _conversationsSubscription?.cancel();
    _messagesSubscription?.cancel();
    _typingSubscription?.cancel();
    _typingTimer?.cancel();
    super.dispose();
  }

  /// Clear all state (for logout)
  void clearAll() {
    _conversationsSubscription?.cancel();
    _messagesSubscription?.cancel();
    _typingSubscription?.cancel();
    _typingTimer?.cancel();

    _conversations = [];
    _isLoadingConversations = false;
    _conversationsError = null;

    _activeConversationId = null;
    _messages = [];
    _isLoadingMessages = false;
    _messagesError = null;

    _typingUsers = [];
    _isCurrentUserTyping = false;

    _isSendingMessage = false;
    _sendError = null;

    notifyListeners();
  }
}
