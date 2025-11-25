import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import '../providers/messaging_provider.dart';

/// Message input bar with text input and attachment options
/// 
/// Features:
/// - Text input
/// - Image attachments
/// - Document attachments
/// - Voice note recording (placeholder)
/// - Typing indicators
class MessageInputBar extends StatefulWidget {
  final TextEditingController controller;
  final String conversationId;
  final String currentUserId;
  final String currentUserRole;
  final VoidCallback onSend;
  final Function(String) onTyping;

  const MessageInputBar({
    super.key,
    required this.controller,
    required this.conversationId,
    required this.currentUserId,
    required this.currentUserRole,
    required this.onSend,
    required this.onTyping,
  });

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar> {
  bool _showAttachmentOptions = false;
  final ImagePicker _imagePicker = ImagePicker();

  void _handleSendImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image == null || !mounted) return;

      final messagingProvider = context.read<MessagingProvider>();
      final success = await messagingProvider.sendImageMessage(
        conversationId: widget.conversationId,
        senderId: widget.currentUserId,
        senderRole: widget.currentUserRole,
        imageFile: File(image.path),
      );

      if (success) {
        setState(() => _showAttachmentOptions = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send image: $e')),
        );
      }
    }
  }

  void _handleSendDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt'],
      );

      if (result == null || result.files.isEmpty || !mounted) return;

      final file = result.files.first;
      if (file.path == null) return;

      final messagingProvider = context.read<MessagingProvider>();
      final success = await messagingProvider.sendDocumentMessage(
        conversationId: widget.conversationId,
        senderId: widget.currentUserId,
        senderRole: widget.currentUserRole,
        documentFile: File(file.path!),
        fileName: file.name,
      );

      if (success) {
        setState(() => _showAttachmentOptions = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send document: $e')),
        );
      }
    }
  }

  void _handleVoiceNote() {
    // TODO: Implement voice note recording
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voice notes coming soon!')),
    );
    setState(() => _showAttachmentOptions = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Attachment options
        if (_showAttachmentOptions)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  icon: Icons.photo_library,
                  label: 'Image',
                  onTap: _handleSendImage,
                  color: Colors.blue,
                ),
                _buildAttachmentOption(
                  icon: Icons.insert_drive_file,
                  label: 'Document',
                  onTap: _handleSendDocument,
                  color: Colors.orange,
                ),
                _buildAttachmentOption(
                  icon: Icons.mic,
                  label: 'Voice',
                  onTap: _handleVoiceNote,
                  color: Colors.red,
                ),
              ],
            ),
          ),

        // Input bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                // Attachment button
                IconButton(
                  icon: Icon(
                    _showAttachmentOptions ? Icons.close : Icons.add,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: () {
                    setState(() => _showAttachmentOptions = !_showAttachmentOptions);
                  },
                ),

                // Text input
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onChanged: widget.onTyping,
                    onSubmitted: (_) => widget.onSend(),
                  ),
                ),

                const SizedBox(width: 8),

                // Send button
                Consumer<MessagingProvider>(
                  builder: (context, provider, child) {
                    if (provider.isSendingMessage) {
                      return const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }

                    return IconButton(
                      icon: Icon(
                        Icons.send,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      onPressed: widget.onSend,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
