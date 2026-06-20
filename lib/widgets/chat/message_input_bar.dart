import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/message_model.dart';
import '../neumorphic/neumorphic_button.dart';
import '../neumorphic/neumorphic_input.dart';

class MessageInputBar extends StatelessWidget {
  const MessageInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onEmojiTap,
    required this.onAttachImage,
    required this.onCameraTap,
    required this.onVoiceTap,
    required this.onVoiceLongPressStart,
    required this.onVoiceLongPressEnd,
    required this.isRecording,
    required this.recordingSeconds,
    this.replyToMessage,
    this.editingMessage,
    this.onCancelReply,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onEmojiTap;
  final VoidCallback onAttachImage;
  final VoidCallback onCameraTap;
  final VoidCallback onVoiceTap;
  final VoidCallback onVoiceLongPressStart;
  final VoidCallback onVoiceLongPressEnd;
  final bool isRecording;
  final int recordingSeconds;
  final MessageModel? replyToMessage;
  final MessageModel? editingMessage;
  final VoidCallback? onCancelReply;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (replyToMessage != null || editingMessage != null)
          _buildBanner(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Row(
            children: [
              Expanded(
                child: NeumorphicInput(
                  controller: controller,
                  hintText: isRecording
                      ? 'Recording... ${recordingSeconds}s'
                      : 'Type a message',
                  prefixIcon: GestureDetector(
                    onTap: onEmojiTap,
                    child: const Icon(
                      Icons.emoji_emotions_rounded,
                      color: AppColors.accent,
                      size: 24,
                    ),
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onAttachImage,
                        icon: const Icon(
                          Icons.attach_file_rounded,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                      IconButton(
                        onPressed: onCameraTap,
                        icon: const Icon(
                          Icons.camera_alt_rounded,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  onSubmitted: (_) => onSend(),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onVoiceTap,
                onLongPressStart: (_) => onVoiceLongPressStart(),
                onLongPressEnd: (_) => onVoiceLongPressEnd(),
                child: NeumorphicButton(
                  onPressed: onVoiceTap,
                  isAccent: true,
                  size: 56,
                  child: Icon(
                    isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBanner() {
    final isEditing = editingMessage != null;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            isEditing ? Icons.edit_rounded : Icons.reply_rounded,
            color: AppColors.accent,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isEditing
                  ? 'Editing message'
                  : replyToMessage?.text ?? 'Reply',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            onPressed: onCancelReply,
            icon: const Icon(Icons.close_rounded, size: 18),
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
