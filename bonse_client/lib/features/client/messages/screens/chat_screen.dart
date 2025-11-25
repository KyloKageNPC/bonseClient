import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/messaging_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input_bar.dart';
import '../widgets/typing_indicator.dart';

/// Chat screen showing conversation between client and therapist
/// 
/// Features:
/// - Real-time message updates
/// - Message bubbles (text, images, voice notes, documents)
/// - Typing indicators
/// - Message input with attachments
/// - Read receipts
class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String currentUserId;
  final String currentUserRole; // 'client' or 'therapist'

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.currentUserId,
    required this.currentUserRole,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    
    // Load conversation and messages
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final messagingProvider = context.read<MessagingProvider>();
      messagingProvider.setActiveConversation(
        widget.conversationId,
        widget.currentUserId,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final messagingProvider = context.read<MessagingProvider>();
    messagingProvider.sendTextMessage(
      conversationId: widget.conversationId,
      senderId: widget.currentUserId,
      senderRole: widget.currentUserRole,
      content: content,
    ).then((success) {
      if (success) {
        _messageController.clear();
        // Scroll to bottom after message is sent
        Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
      }
    });
  }

  void _handleTyping(String text) {
    final messagingProvider = context.read<MessagingProvider>();
    messagingProvider.setTypingStatus(
      widget.conversationId,
      widget.currentUserId,
      text.isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<MessagingProvider>(
          builder: (context, provider, child) {
            final conversation = provider.activeConversation;
            if (conversation == null) {
              return const Text('Chat');
            }

            // Show other person's name
            final otherPersonName = widget.currentUserRole == 'client'
                ? conversation.therapistName
                : conversation.clientName;
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherPersonName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                if (provider.typingUsers.isNotEmpty)
                  const Text(
                    'typing...',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () {
              // TODO: Implement video call
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Video call coming soon!')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () {
              // TODO: Implement voice call
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Voice call coming soon!')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: Consumer<MessagingProvider>(
              builder: (context, provider, child) {
                if (provider.isLoadingMessages) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (provider.messagesError != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          provider.messagesError!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            provider.setActiveConversation(
                              widget.conversationId,
                              widget.currentUserId,
                            );
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start a conversation!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Scroll to bottom when messages change
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.messages.length + (provider.typingUsers.isNotEmpty ? 1 : 0),
                  itemBuilder: (context, index) {
                    // Show typing indicator at the end
                    if (index == provider.messages.length) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: TypingIndicator(),
                      );
                    }

                    final message = provider.messages[index];
                    final isCurrentUser = message.senderId == widget.currentUserId;

                    return MessageBubble(
                      message: message,
                      isCurrentUser: isCurrentUser,
                      key: ValueKey(message.id),
                    );
                  },
                );
              },
            ),
          ),

          // Error message for send failures
          Consumer<MessagingProvider>(
            builder: (context, provider, child) {
              if (provider.sendError != null) {
                return Container(
                  color: Colors.red[50],
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.sendError!,
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),

          // Message input
          MessageInputBar(
            controller: _messageController,
            conversationId: widget.conversationId,
            currentUserId: widget.currentUserId,
            currentUserRole: widget.currentUserRole,
            onSend: _sendMessage,
            onTyping: _handleTyping,
          ),
        ],
      ),
    );
  }
}
