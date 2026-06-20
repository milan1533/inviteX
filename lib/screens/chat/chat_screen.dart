import 'dart:async';
import 'dart:io';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/chat_model.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/chat/message_input_bar.dart';
import '../../widgets/chat/typing_indicator.dart';
import '../../widgets/common/glass_background.dart';
import '../../widgets/common/premium_icon.dart';
import '../../widgets/neumorphic/neumorphic_avatar.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.chat});

  final ChatModel chat;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _picker = ImagePicker();
  bool _showEmojiPicker = false;
  Timer? _typingTimer;
  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      final userId = auth.currentUser?.id;
      if (userId == null) return;

      chatProvider.initialize(
        chatId: widget.chat.id,
        otherUser: _otherUserFromChat(),
        currentUserId: userId,
      );
    });

    _messageController.addListener(_onTextChanged);
  }

  UserModel _otherUserFromChat() {
    return UserModel(
      id: widget.chat.otherUserId ?? '',
      username: '',
      displayName: widget.chat.otherUserName ?? 'Friend',
      password: '',
      inviteCode: '',
      photoUrl: widget.chat.otherUserPhotoUrl,
      isOnline: widget.chat.otherUserOnline,
      createdAt: DateTime.now(),
    );
  }

  void _onTextChanged() {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.setTyping(true);
    _typingTimer?.cancel();
    _typingTimer = Timer(AppConstants.typingTimeout, () {
      chatProvider.setTyping(false);
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;

    await context.read<ChatProvider>().sendText(text);
    _messageController.clear();
    setState(() => _showEmojiPicker = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await _picker.pickImage(source: source, imageQuality: 80);
    if (!mounted || image == null) return;
    await context.read<ChatProvider>().sendImage(File(image.path));
  }

  void _showMessageActions(MessageModel message, bool isMe) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.secondaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.reply_rounded, color: AppColors.accent),
                title: const Text('Reply'),
                onTap: () {
                  Navigator.pop(context);
                  context.read<ChatProvider>().setReplyTo(message);
                },
              ),
              if (isMe && message.type == MessageType.text)
                ListTile(
                  leading:
                      const Icon(Icons.edit_rounded, color: AppColors.accent),
                  title: const Text('Edit'),
                  onTap: () {
                    Navigator.pop(context);
                    context.read<ChatProvider>().setEditing(message);
                    _messageController.text = message.text ?? '';
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.accent),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  context.read<ChatProvider>().deleteMessage(message);
                },
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  children: ['👍', '❤️', '😂', '😮', '😢', '🔥'].map((emoji) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        context
                            .read<ChatProvider>()
                            .toggleReaction(message, emoji);
                      },
                      child: Text(emoji, style: const TextStyle(fontSize: 28)),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingTimer?.cancel();
    _recordingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final chatProvider = context.watch<ChatProvider>();
    final currentUserId = auth.currentUser?.id ?? '';
    final otherUserId = widget.chat.otherUserId ?? '';

    return GlassScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            NeumorphicAvatar(
              imageUrl: widget.chat.otherUserPhotoUrl,
              size: 40,
              showOnline: true,
              isOnline: widget.chat.otherUserOnline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.chat.otherUserName ?? 'Chat',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  chatProvider.isOtherTyping
                      ? const Row(
                          children: [
                            Text(
                              'Typing',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(width: 4),
                            TypingIndicator(),
                          ],
                        )
                      : Text(
                          widget.chat.otherUserOnline
                              ? 'Online'
                              : 'Offline',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PremiumIcon(
            icon: Icons.call_rounded,
            size: 42,
            iconSize: 20,
            isAccent: true,
            borderRadius: 14,
            onTap: () {},
          ),
          const SizedBox(width: 8),
          PremiumIcon(
            icon: Icons.videocam_rounded,
            size: 42,
            iconSize: 20,
            borderRadius: 14,
            onTap: () {},
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              reverse: true,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: chatProvider.messages.length,
              itemBuilder: (context, index) {
                final message = chatProvider.messages[index];
                final isMe = message.senderId == currentUserId;
                return MessageBubble(
                  message: message,
                  isMe: isMe,
                  currentUserId: currentUserId,
                  otherUserId: otherUserId,
                  onLongPress: () => _showMessageActions(message, isMe),
                  onReactionTap: (emoji) =>
                      chatProvider.toggleReaction(message, emoji),
                );
              },
            ),
          ),
          MessageInputBar(
            controller: _messageController,
            onSend: _sendMessage,
            onEmojiTap: () =>
                setState(() => _showEmojiPicker = !_showEmojiPicker),
            onAttachImage: () => _pickImage(ImageSource.gallery),
            onCameraTap: () => _pickImage(ImageSource.camera),
            onVoiceTap: () async {
              if (chatProvider.isRecording) {
                await chatProvider.stopRecordingAndSend();
                _recordingTimer?.cancel();
              } else {
                await chatProvider.startRecording();
                _recordingTimer = Timer.periodic(
                  const Duration(seconds: 1),
                  (_) => chatProvider.incrementRecordingSeconds(),
                );
              }
            },
            onVoiceLongPressStart: () async {
              await chatProvider.startRecording();
              _recordingTimer = Timer.periodic(
                const Duration(seconds: 1),
                (_) => chatProvider.incrementRecordingSeconds(),
              );
            },
            onVoiceLongPressEnd: () async {
              await chatProvider.stopRecordingAndSend();
              _recordingTimer?.cancel();
            },
            isRecording: chatProvider.isRecording,
            recordingSeconds: chatProvider.recordingSeconds,
            replyToMessage: chatProvider.replyToMessage,
            editingMessage: chatProvider.editingMessage,
            onCancelReply: () {
              chatProvider.setReplyTo(null);
              chatProvider.setEditing(null);
              _messageController.clear();
            },
          ),
          if (_showEmojiPicker)
            SizedBox(
              height: 280,
              child: EmojiPicker(
                onEmojiSelected: (category, emoji) {
                  _messageController
                    ..text += emoji.emoji
                    ..selection = TextSelection.fromPosition(
                      TextPosition(offset: _messageController.text.length),
                    );
                },
                config: Config(
                  height: 280,
                  checkPlatformCompatibility: true,
                  emojiViewConfig: EmojiViewConfig(
                    backgroundColor: AppColors.primaryBackground,
                    columns: 8,
                  ),
                  skinToneConfig: const SkinToneConfig(enabled: true),
                  categoryViewConfig: CategoryViewConfig(
                    backgroundColor: AppColors.secondaryBackground,
                    iconColorSelected: AppColors.accent,
                  ),
                  bottomActionBarConfig: const BottomActionBarConfig(
                    backgroundColor: AppColors.secondaryBackground,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
