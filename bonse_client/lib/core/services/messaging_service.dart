import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/message.dart';

/// Service for managing real-time messaging between clients and therapists
/// 
/// Handles:
/// - Fetching conversations
/// - Sending/receiving messages
/// - Real-time message streams
/// - Read receipts
/// - Typing indicators
/// - File uploads (images, voice notes, documents)
class MessagingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ==================== Conversations ====================

  /// Get all conversations for a specific user
  /// 
  /// Returns a stream of conversations ordered by last message timestamp
  Stream<List<Conversation>> getConversationsStream(String userId) {
    return _firestore
        .collection('conversations')
        .where(Filter.or(
          Filter('client_id', isEqualTo: userId),
          Filter('therapist_id', isEqualTo: userId),
        ))
        .orderBy('last_message_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Conversation.fromFirestore(doc))
          .toList();
    });
  }

  /// Get a single conversation by ID
  Future<Conversation?> getConversation(String conversationId) async {
    final doc = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .get();

    if (!doc.exists) return null;
    return Conversation.fromFirestore(doc);
  }

  /// Create a new conversation between client and therapist
  /// 
  /// If conversation already exists, returns existing one
  Future<Conversation> createOrGetConversation({
    required String clientId,
    required String therapistId,
    required String clientName,
    required String therapistName,
    String? clientImageUrl,
    String? therapistImageUrl,
  }) async {
    // Check if conversation already exists
    final existingQuery = await _firestore
        .collection('conversations')
        .where('client_id', isEqualTo: clientId)
        .where('therapist_id', isEqualTo: therapistId)
        .limit(1)
        .get();

    if (existingQuery.docs.isNotEmpty) {
      return Conversation.fromFirestore(existingQuery.docs.first);
    }

    // Create new conversation
    final conversationId = 'conv_${clientId}_$therapistId';
    final conversationData = {
      'client_id': clientId,
      'therapist_id': therapistId,
      'client_name': clientName,
      'client_image_url': clientImageUrl,
      'therapist_name': therapistName,
      'therapist_image_url': therapistImageUrl,
      'last_message': null,
      'last_message_at': FieldValue.serverTimestamp(),
      'unread_count_client': 0,
      'unread_count_therapist': 0,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .set(conversationData);

    // Fetch and return the created conversation
    final doc = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .get();
    return Conversation.fromFirestore(doc);
  }

  /// Mark all unread messages in a conversation as read for current user
  Future<void> markConversationAsRead(String conversationId, String userId) async {
    final conversationDoc = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .get();

    if (!conversationDoc.exists) return;

    final conversation = Conversation.fromFirestore(conversationDoc);
    
    // Determine which unread count to reset based on user role
    String unreadCountField;
    if (conversation.clientId == userId) {
      unreadCountField = 'unread_count_client';
    } else {
      unreadCountField = 'unread_count_therapist';
    }

    // Reset unread count
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .update({unreadCountField: 0});

    // Mark all unread messages in this conversation as read
    final unreadMessages = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .where('is_read', isEqualTo: false)
        .where('sender_id', isNotEqualTo: userId)
        .get();

    final batch = _firestore.batch();
    for (var doc in unreadMessages.docs) {
      batch.update(doc.reference, {
        'is_read': true,
        'read_at': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  // ==================== Messages ====================

  /// Get real-time stream of messages for a conversation
  /// 
  /// Messages are ordered by creation time (oldest first)
  Stream<List<Message>> getMessagesStream(String conversationId) {
    return _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('created_at', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Message.fromFirestore(doc))
          .toList();
    });
  }

  /// Get paginated messages (for loading history)
  /// 
  /// [limit] - Number of messages to fetch
  /// [startAfter] - Document snapshot to start after (for pagination)
  Future<List<Message>> getMessagesPaginated(
    String conversationId, {
    int limit = 50,
    DocumentSnapshot? startAfter,
  }) async {
    Query query = _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('created_at', descending: true)
        .limit(limit);

    if (startAfter != null) {
      query = query.startAfterDocument(startAfter);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => Message.fromFirestore(doc))
        .toList()
        .reversed
        .toList(); // Reverse to show oldest first
  }

  /// Send a text message
  Future<Message> sendTextMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required String content,
  }) async {
    return await _sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      senderRole: senderRole,
      content: content,
      messageType: MessageType.text,
    );
  }

  /// Send an image message
  Future<Message> sendImageMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required File imageFile,
    String? caption,
  }) async {
    // Upload image to Firebase Storage
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.path.split('/').last}';
    final String storagePath = 'conversations/$conversationId/images/$fileName';
    
    final uploadTask = await _storage.ref(storagePath).putFile(imageFile);
    final String downloadUrl = await uploadTask.ref.getDownloadURL();
    
    final int fileSize = await imageFile.length();

    return await _sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      senderRole: senderRole,
      content: caption ?? 'Sent an image',
      messageType: MessageType.image,
      attachmentUrl: downloadUrl,
      attachmentName: fileName,
      attachmentSize: fileSize,
    );
  }

  /// Send a voice note message
  Future<Message> sendVoiceNoteMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required File audioFile,
    required int durationSeconds,
  }) async {
    // Upload voice note to Firebase Storage
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}_voice_note.m4a';
    final String storagePath = 'conversations/$conversationId/voice_notes/$fileName';
    
    final uploadTask = await _storage.ref(storagePath).putFile(audioFile);
    final String downloadUrl = await uploadTask.ref.getDownloadURL();
    
    final int fileSize = await audioFile.length();

    return await _sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      senderRole: senderRole,
      content: 'Sent a voice note',
      messageType: MessageType.voiceNote,
      attachmentUrl: downloadUrl,
      attachmentName: fileName,
      attachmentSize: fileSize,
      duration: durationSeconds,
    );
  }

  /// Send a document message
  Future<Message> sendDocumentMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required File documentFile,
    required String fileName,
  }) async {
    // Upload document to Firebase Storage
    final String storagePath = 'conversations/$conversationId/documents/${DateTime.now().millisecondsSinceEpoch}_$fileName';
    
    final uploadTask = await _storage.ref(storagePath).putFile(documentFile);
    final String downloadUrl = await uploadTask.ref.getDownloadURL();
    
    final int fileSize = await documentFile.length();

    return await _sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      senderRole: senderRole,
      content: 'Sent a document: $fileName',
      messageType: MessageType.document,
      attachmentUrl: downloadUrl,
      attachmentName: fileName,
      attachmentSize: fileSize,
    );
  }

  /// Internal method to send a message (used by all message type methods)
  Future<Message> _sendMessage({
    required String conversationId,
    required String senderId,
    required String senderRole,
    required String content,
    required MessageType messageType,
    String? attachmentUrl,
    String? attachmentName,
    int? attachmentSize,
    int? duration,
  }) async {
    final messageData = {
      'sender_id': senderId,
      'sender_role': senderRole,
      'content': content,
      'type': messageType.value,
      'attachment_url': attachmentUrl,
      'attachment_name': attachmentName,
      'attachment_size': attachmentSize,
      'duration': duration,
      'is_read': false,
      'read_at': null,
      'created_at': FieldValue.serverTimestamp(),
    };

    // Add message to subcollection
    final messageRef = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .add(messageData);

    // Update conversation's last message
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .update({
      'last_message': {
        'content': content,
        'sender_role': senderRole,
        'created_at': FieldValue.serverTimestamp(),
        'type': messageType.value,
      },
      'last_message_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
      // Increment unread count for receiver
      senderRole == 'client' 
          ? 'unread_count_therapist' 
          : 'unread_count_client': FieldValue.increment(1),
    });

    // Fetch and return the created message
    final messageDoc = await messageRef.get();
    return Message.fromFirestore(messageDoc);
  }

  /// Mark a specific message as read
  Future<void> markMessageAsRead(String conversationId, String messageId) async {
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc(messageId)
        .update({
      'is_read': true,
      'read_at': FieldValue.serverTimestamp(),
    });
  }

  // ==================== Typing Indicators ====================

  /// Update typing status for current user in a conversation
  Future<void> updateTypingStatus(
    String conversationId,
    String userId,
    bool isTyping,
  ) async {
    await _firestore
        .collection('typing_indicators')
        .doc(conversationId)
        .set({
      userId: {
        'is_typing': isTyping,
        'updated_at': FieldValue.serverTimestamp(),
      }
    }, SetOptions(merge: true));
  }

  /// Get typing status stream for a conversation
  /// 
  /// Returns a stream of user IDs who are currently typing
  Stream<List<String>> getTypingStatusStream(String conversationId, String currentUserId) {
    return _firestore
        .collection('typing_indicators')
        .doc(conversationId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return <String>[];

      final data = snapshot.data() as Map<String, dynamic>;
      final List<String> typingUsers = [];

      data.forEach((userId, value) {
        if (userId != currentUserId) {
          final userTyping = value as Map<String, dynamic>;
          if (userTyping['is_typing'] == true) {
            // Check if updated within last 10 seconds
            final updatedAt = (userTyping['updated_at'] as Timestamp?)?.toDate();
            if (updatedAt != null) {
              final difference = DateTime.now().difference(updatedAt);
              if (difference.inSeconds < 10) {
                typingUsers.add(userId);
              }
            }
          }
        }
      });

      return typingUsers;
    });
  }

  // ==================== Utilities ====================

  /// Delete a message (soft delete by hiding it)
  Future<void> deleteMessage(String conversationId, String messageId) async {
    await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .doc(messageId)
        .update({'is_deleted': true});
  }

  /// Get unread message count for a specific conversation
  Future<int> getUnreadMessageCount(String conversationId, String userId) async {
    final conversationDoc = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .get();

    if (!conversationDoc.exists) return 0;

    final conversation = Conversation.fromFirestore(conversationDoc);
    
    if (conversation.clientId == userId) {
      return conversation.unreadCountClient;
    } else {
      return conversation.unreadCountTherapist;
    }
  }

  /// Search messages in a conversation
  Future<List<Message>> searchMessages(String conversationId, String query) async {
    // Note: Firestore doesn't support full-text search natively
    // This is a basic implementation - for production, use Algolia or similar
    final messages = await _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .where('type', isEqualTo: 'text')
        .get();

    return messages.docs
        .map((doc) => Message.fromFirestore(doc))
        .where((message) => 
            message.content?.toLowerCase().contains(query.toLowerCase()) ?? false)
        .toList();
  }
}
