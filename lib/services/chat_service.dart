import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/firestore_paths.dart';
import '../core/utils/chat_id_utils.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'storage_service.dart';
import 'user_service.dart';

class ChatService {
  ChatService({
    UserService? userService,
    StorageService? storageService,
  })  : _userService = userService ?? UserService(),
        _storageService = storageService ?? StorageService();

  final UserService _userService;
  final StorageService _storageService;
  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _chats =>
      FirebaseService.firestore.collection(FirestorePaths.chats);

  CollectionReference<Map<String, dynamic>> _messages(String chatId) =>
      _chats.doc(chatId).collection(FirestorePaths.messages);

  CollectionReference<Map<String, dynamic>> _typing(String chatId) =>
      _chats.doc(chatId).collection(FirestorePaths.typing);

  Future<String> getOrCreateChat(String userId1, String userId2) async {
    final chatId = ChatIdUtils.generate(userId1, userId2);
    final doc = await _chats.doc(chatId).get();
    if (!doc.exists) {
      await _chats.doc(chatId).set({
        'participants': [userId1, userId2],
        'lastMessage': null,
        'lastMessageAt': null,
        'unreadCount': {userId1: 0, userId2: 0},
      });
    }
    return chatId;
  }

  Stream<List<ChatModel>> watchChats(String currentUserId) {
    return _chats
        .where('participants', arrayContains: currentUserId)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      final chats = <ChatModel>[];
      for (final doc in snapshot.docs) {
        var chat = ChatModel.fromFirestore(doc);
        final otherId = ChatIdUtils.otherParticipantId(
          chat.participants,
          currentUserId,
        );
        final otherUser = await _userService.getUser(otherId);
        chat = chat.copyWith(
          otherUserId: otherId,
          otherUserName: otherUser?.displayName,
          otherUserPhotoUrl: otherUser?.photoUrl,
          otherUserOnline: otherUser?.isOnline ?? false,
        );
        chats.add(chat);
      }
      return chats;
    });
  }

  Stream<List<MessageModel>> watchMessages(String chatId) {
    return _messages(chatId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(MessageModel.fromFirestore).toList(),
        );
  }

  Stream<bool> watchTyping(String chatId, String otherUserId) {
    return _typing(chatId).doc(otherUserId).snapshots().map((doc) {
      if (!doc.exists) return false;
      final data = doc.data();
      final isTyping = data?['isTyping'] as bool? ?? false;
      final updatedAt = (data?['updatedAt'] as Timestamp?)?.toDate();
      if (updatedAt == null) return false;
      return isTyping &&
          DateTime.now().difference(updatedAt).inSeconds < 5;
    });
  }

  Future<void> setTyping(String chatId, String userId, bool isTyping) async {
    await _typing(chatId).doc(userId).set({
      'isTyping': isTyping,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<MessageModel> sendTextMessage({
    required String chatId,
    required String senderId,
    required String text,
    MessageModel? replyTo,
  }) async {
    final messageId = _uuid.v4();
    final message = MessageModel(
      id: messageId,
      chatId: chatId,
      senderId: senderId,
      type: MessageType.text,
      text: text.trim(),
      replyToMessageId: replyTo?.id,
      replyToText: replyTo?.isDeleted == true ? 'Message deleted' : replyTo?.text,
      replyToSenderId: replyTo?.senderId,
      createdAt: DateTime.now(),
    );

    await _saveMessage(chatId, message);
    return message;
  }

  Future<MessageModel> sendImageMessage({
    required String chatId,
    required String senderId,
    required File imageFile,
    MessageModel? replyTo,
  }) async {
    final messageId = _uuid.v4();
    final mediaUrl = await _storageService.uploadChatImage(
      imageFile,
      chatId,
      messageId,
    );

    final message = MessageModel(
      id: messageId,
      chatId: chatId,
      senderId: senderId,
      type: MessageType.image,
      mediaUrl: mediaUrl,
      replyToMessageId: replyTo?.id,
      replyToText: replyTo?.isDeleted == true ? 'Message deleted' : replyTo?.text,
      replyToSenderId: replyTo?.senderId,
      createdAt: DateTime.now(),
    );

    await _saveMessage(chatId, message, preview: '📷 Photo');
    return message;
  }

  Future<MessageModel> sendVoiceMessage({
    required String chatId,
    required String senderId,
    required File voiceFile,
    required int durationSeconds,
  }) async {
    final messageId = _uuid.v4();
    final mediaUrl = await _storageService.uploadVoiceMessage(
      voiceFile,
      chatId,
      messageId,
    );

    final message = MessageModel(
      id: messageId,
      chatId: chatId,
      senderId: senderId,
      type: MessageType.voice,
      mediaUrl: mediaUrl,
      voiceDurationSeconds: durationSeconds,
      createdAt: DateTime.now(),
    );

    await _saveMessage(chatId, message, preview: '🎤 Voice message');
    return message;
  }

  Future<void> _saveMessage(
    String chatId,
    MessageModel message, {
    String? preview,
  }) async {
    final chatDoc = await _chats.doc(chatId).get();
    if (!chatDoc.exists) return;

    final participants =
        List<String>.from(chatDoc.data()?['participants'] as List? ?? []);

    final batch = FirebaseService.firestore.batch();
    batch.set(_messages(chatId).doc(message.id), message.toFirestore());

    final unreadUpdate = <String, dynamic>{};
    for (final participant in participants) {
      if (participant == message.senderId) {
        unreadUpdate['unreadCount.$participant'] = 0;
      } else {
        unreadUpdate['unreadCount.$participant'] = FieldValue.increment(1);
      }
    }

    batch.update(_chats.doc(chatId), {
      'lastMessage': preview ?? message.text ?? '',
      'lastMessageAt': FieldValue.serverTimestamp(),
      ...unreadUpdate,
    });

    await batch.commit();
  }

  Future<void> markMessagesDelivered({
    required String chatId,
    required String currentUserId,
    required List<MessageModel> messages,
  }) async {
    final batch = FirebaseService.firestore.batch();
    if (messages.isEmpty) return;
    var hasUpdates = false;
    for (final message in messages) {
      if (message.senderId == currentUserId) continue;
      if (message.deliveredTo.contains(currentUserId)) continue;
      batch.update(_messages(chatId).doc(message.id), {
        'deliveredTo': FieldValue.arrayUnion([currentUserId]),
      });
      hasUpdates = true;
    }
    if (hasUpdates) {
      await batch.commit();
    }
  }

  Future<void> markMessagesSeen({
    required String chatId,
    required String currentUserId,
    required List<MessageModel> messages,
  }) async {
    final batch = FirebaseService.firestore.batch();
    var hasUpdates = false;
    for (final message in messages) {
      if (message.senderId == currentUserId) continue;
      if (message.seenBy.contains(currentUserId)) continue;
      batch.update(_messages(chatId).doc(message.id), {
        'deliveredTo': FieldValue.arrayUnion([currentUserId]),
        'seenBy': FieldValue.arrayUnion([currentUserId]),
      });
      hasUpdates = true;
    }
    if (hasUpdates) {
      await batch.commit();
    }

    await _chats.doc(chatId).update({
      'unreadCount.$currentUserId': 0,
    });
  }

  Future<void> editMessage({
    required String chatId,
    required String messageId,
    required String newText,
  }) async {
    await _messages(chatId).doc(messageId).update({
      'text': newText.trim(),
      'isEdited': true,
      'editedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
  }) async {
    await _messages(chatId).doc(messageId).update({
      'isDeleted': true,
      'text': null,
      'mediaUrl': null,
    });
  }

  Future<void> toggleReaction({
    required String chatId,
    required String messageId,
    required String userId,
    required String emoji,
  }) async {
    final doc = await _messages(chatId).doc(messageId).get();
    if (!doc.exists) return;

    final reactions = Map<String, String>.from(
      (doc.data()?['reactions'] as Map<String, dynamic>?) ?? {},
    );

    if (reactions[userId] == emoji) {
      reactions.remove(userId);
    } else {
      reactions[userId] = emoji;
    }

    await _messages(chatId).doc(messageId).update({'reactions': reactions});
  }

  Future<ChatModel?> getChatWithUser(
    String currentUserId,
    UserModel otherUser,
  ) async {
    final chatId = ChatIdUtils.generate(currentUserId, otherUser.id);
    final doc = await _chats.doc(chatId).get();
    if (!doc.exists) return null;

    return ChatModel.fromFirestore(doc).copyWith(
      otherUserId: otherUser.id,
      otherUserName: otherUser.displayName,
      otherUserPhotoUrl: otherUser.photoUrl,
      otherUserOnline: otherUser.isOnline,
    );
  }
}
