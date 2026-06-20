import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/neumorphic_decorations.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/message_model.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.currentUserId,
    required this.otherUserId,
    required this.onLongPress,
    required this.onReactionTap,
  });

  final MessageModel message;
  final bool isMe;
  final String currentUserId;
  final String otherUserId;
  final VoidCallback onLongPress;
  final ValueChanged<String> onReactionTap;

  @override
  Widget build(BuildContext context) {
    if (message.isDeleted) {
      return _buildBubble(
        child: Text(
          'Message deleted',
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.8),
            fontStyle: FontStyle.italic,
            fontSize: 14,
          ),
        ),
      );
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment:
            isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (message.replyToText != null) _buildReplyPreview(),
          _buildBubble(child: _buildContent()),
          if (message.reactions.isNotEmpty) _buildReactions(),
        ],
      ),
    );
  }

  Widget _buildReplyPreview() {
    return Container(
      margin: EdgeInsets.only(
        bottom: 6,
        left: isMe ? 40 : 0,
        right: isMe ? 0 : 40,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryBackground.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        message.replyToText!,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildBubble({required Widget child}) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 280),
      margin: EdgeInsets.only(
        top: 4,
        bottom: 4,
        left: isMe ? 48 : 0,
        right: isMe ? 0 : 48,
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
      decoration: isMe
          ? NeumorphicDecorations.sentMessageBubble()
          : NeumorphicDecorations.receivedMessageBubble(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: child,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.isEdited)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    'edited',
                    style: TextStyle(
                      color: (isMe ? Colors.white : AppColors.textSecondary)
                          .withValues(alpha: 0.7),
                      fontSize: 10,
                    ),
                  ),
                ),
              Text(
                DateFormatter.messageTime(message.createdAt),
                style: TextStyle(
                  color: (isMe ? Colors.white : AppColors.textSecondary)
                      .withValues(alpha: 0.75),
                  fontSize: 10,
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 4),
                _buildStatusIcon(),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.text ?? '',
          style: TextStyle(
            color: isMe ? AppColors.textPrimary : AppColors.textPrimary,
            fontSize: 15,
            height: 1.35,
          ),
        );
      case MessageType.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: CachedNetworkImage(
            imageUrl: message.mediaUrl ?? '',
            width: 220,
            fit: BoxFit.cover,
            placeholder: (_, _) => const SizedBox(
              width: 220,
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        );
      case MessageType.voice:
        return VoiceMessagePlayer(
          url: message.mediaUrl ?? '',
          durationSeconds: message.voiceDurationSeconds ?? 0,
          isMe: isMe,
        );
    }
  }

  Widget _buildStatusIcon() {
    final status = message.statusFor(currentUserId, otherUserId);
    IconData icon;
    Color color = Colors.white.withValues(alpha: 0.8);

    switch (status) {
      case MessageStatus.sent:
        icon = Icons.check_rounded;
      case MessageStatus.delivered:
        icon = Icons.done_all_rounded;
      case MessageStatus.seen:
        icon = Icons.done_all_rounded;
        color = Colors.lightBlueAccent;
      case MessageStatus.sending:
        icon = Icons.access_time_rounded;
    }

    return Icon(icon, size: 14, color: color);
  }

  Widget _buildReactions() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 4,
        children: message.reactions.entries.map((entry) {
          return GestureDetector(
            onTap: () => onReactionTap(entry.value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.secondaryBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(entry.value, style: const TextStyle(fontSize: 14)),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class VoiceMessagePlayer extends StatefulWidget {
  const VoiceMessagePlayer({
    super.key,
    required this.url,
    required this.durationSeconds,
    required this.isMe,
  });

  final String url;
  final int durationSeconds;
  final bool isMe;

  @override
  State<VoiceMessagePlayer> createState() => _VoiceMessagePlayerState();
}

class _VoiceMessagePlayerState extends State<VoiceMessagePlayer> {
  final _player = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }
    await _player.play(UrlSource(widget.url));
    setState(() => _playing = true);
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: _togglePlay,
          icon: Icon(
            _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: widget.isMe ? Colors.white : AppColors.accent,
          ),
        ),
        Text(
          '${widget.durationSeconds}s',
          style: TextStyle(
            color: widget.isMe ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
