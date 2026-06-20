import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../models/message_model.dart';
import '../models/user_model.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  ChatProvider({ChatService? chatService})
      : _chatService = chatService ?? ChatService();

  final ChatService _chatService;
  final AudioRecorder _recorder = AudioRecorder();

  String? _chatId;
  UserModel? _otherUser;
  String? _currentUserId;
  List<MessageModel> _messages = [];
  MessageModel? _replyToMessage;
  MessageModel? _editingMessage;
  bool _isOtherTyping = false;
  bool _isRecording = false;
  int _recordingSeconds = 0;
  String? _error;
  StreamSubscription<bool>? _typingSubscription;

  String? get chatId => _chatId;
  UserModel? get otherUser => _otherUser;
  List<MessageModel> get messages => _messages;
  MessageModel? get replyToMessage => _replyToMessage;
  MessageModel? get editingMessage => _editingMessage;
  bool get isOtherTyping => _isOtherTyping;
  bool get isRecording => _isRecording;
  int get recordingSeconds => _recordingSeconds;
  String? get error => _error;

  Future<void> initialize({
    required String chatId,
    required UserModel otherUser,
    required String currentUserId,
  }) async {
    _chatId = chatId;
    _otherUser = otherUser;
    _currentUserId = currentUserId;

    _chatService.watchMessages(chatId).listen((messages) async {
      _messages = messages;
      notifyListeners();

      if (_currentUserId != null) {
        await _chatService.markMessagesDelivered(
          chatId: chatId,
          currentUserId: _currentUserId!,
          messages: messages,
        );
        await _chatService.markMessagesSeen(
          chatId: chatId,
          currentUserId: _currentUserId!,
          messages: messages,
        );
      }
    });

    _typingSubscription?.cancel();
    _typingSubscription = _chatService
        .watchTyping(chatId, otherUser.id)
        .listen((isTyping) {
      _isOtherTyping = isTyping;
      notifyListeners();
    });
  }

  Future<void> setTyping(bool isTyping) async {
    if (_chatId == null || _currentUserId == null) return;
    await _chatService.setTyping(_chatId!, _currentUserId!, isTyping);
  }

  Future<void> sendText(String text) async {
    if (_chatId == null || _currentUserId == null) return;
    if (text.trim().isEmpty) return;

    if (_editingMessage != null) {
      await _chatService.editMessage(
        chatId: _chatId!,
        messageId: _editingMessage!.id,
        newText: text,
      );
      _editingMessage = null;
      notifyListeners();
      return;
    }

    await _chatService.sendTextMessage(
      chatId: _chatId!,
      senderId: _currentUserId!,
      text: text,
      replyTo: _replyToMessage,
    );
    _replyToMessage = null;
    notifyListeners();
  }

  Future<void> sendImage(File file) async {
    if (_chatId == null || _currentUserId == null) return;
    await _chatService.sendImageMessage(
      chatId: _chatId!,
      senderId: _currentUserId!,
      imageFile: file,
      replyTo: _replyToMessage,
    );
    _replyToMessage = null;
    notifyListeners();
  }

  Future<void> startRecording() async {
    if (!await _recorder.hasPermission()) return;

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );

    _isRecording = true;
    _recordingSeconds = 0;
    notifyListeners();
  }

  Future<void> stopRecordingAndSend() async {
    if (!_isRecording || _chatId == null || _currentUserId == null) return;

    final path = await _recorder.stop();
    _isRecording = false;
    notifyListeners();

    if (path == null) return;

    await _chatService.sendVoiceMessage(
      chatId: _chatId!,
      senderId: _currentUserId!,
      voiceFile: File(path),
      durationSeconds: _recordingSeconds.clamp(1, 999),
    );
    _recordingSeconds = 0;
  }

  Future<void> cancelRecording() async {
    await _recorder.stop();
    _isRecording = false;
    _recordingSeconds = 0;
    notifyListeners();
  }

  void incrementRecordingSeconds() {
    if (_isRecording) {
      _recordingSeconds++;
      notifyListeners();
    }
  }

  void setReplyTo(MessageModel? message) {
    _replyToMessage = message;
    _editingMessage = null;
    notifyListeners();
  }

  void setEditing(MessageModel? message) {
    _editingMessage = message;
    _replyToMessage = null;
    notifyListeners();
  }

  Future<void> deleteMessage(MessageModel message) async {
    if (_chatId == null) return;
    await _chatService.deleteMessage(
      chatId: _chatId!,
      messageId: message.id,
    );
  }

  Future<void> toggleReaction(MessageModel message, String emoji) async {
    if (_chatId == null || _currentUserId == null) return;
    await _chatService.toggleReaction(
      chatId: _chatId!,
      messageId: message.id,
      userId: _currentUserId!,
      emoji: emoji,
    );
  }

  @override
  void dispose() {
    _typingSubscription?.cancel();
    _recorder.dispose();
    if (_chatId != null && _currentUserId != null) {
      _chatService.setTyping(_chatId!, _currentUserId!, false);
    }
    super.dispose();
  }
}
