import 'package:cloud_firestore/cloud_firestore.dart';

enum MessageType { text, image, voice }

enum MessageStatus { sending, sent, delivered, seen }

class MessageModel {
  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.type,
    this.text,
    this.mediaUrl,
    this.voiceDurationSeconds,
    this.replyToMessageId,
    this.replyToText,
    this.replyToSenderId,
    this.reactions = const {},
    this.deliveredTo = const [],
    this.seenBy = const [],
    this.isEdited = false,
    this.isDeleted = false,
    required this.createdAt,
    this.editedAt,
  });

  final String id;
  final String chatId;
  final String senderId;
  final MessageType type;
  final String? text;
  final String? mediaUrl;
  final int? voiceDurationSeconds;
  final String? replyToMessageId;
  final String? replyToText;
  final String? replyToSenderId;
  final Map<String, String> reactions;
  final List<String> deliveredTo;
  final List<String> seenBy;
  final bool isEdited;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? editedAt;

  MessageStatus statusFor(String currentUserId, String otherUserId) {
    if (senderId != currentUserId) return MessageStatus.sent;
    if (seenBy.contains(otherUserId)) return MessageStatus.seen;
    if (deliveredTo.contains(otherUserId)) return MessageStatus.delivered;
    return MessageStatus.sent;
  }

  MessageModel copyWith({
    String? id,
    String? chatId,
    String? senderId,
    MessageType? type,
    String? text,
    String? mediaUrl,
    int? voiceDurationSeconds,
    String? replyToMessageId,
    String? replyToText,
    String? replyToSenderId,
    Map<String, String>? reactions,
    List<String>? deliveredTo,
    List<String>? seenBy,
    bool? isEdited,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? editedAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      type: type ?? this.type,
      text: text ?? this.text,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      voiceDurationSeconds: voiceDurationSeconds ?? this.voiceDurationSeconds,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      replyToText: replyToText ?? this.replyToText,
      replyToSenderId: replyToSenderId ?? this.replyToSenderId,
      reactions: reactions ?? this.reactions,
      deliveredTo: deliveredTo ?? this.deliveredTo,
      seenBy: seenBy ?? this.seenBy,
      isEdited: isEdited ?? this.isEdited,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      editedAt: editedAt ?? this.editedAt,
    );
  }

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return MessageModel(
      id: doc.id,
      chatId: data['chatId'] as String? ?? '',
      senderId: data['senderId'] as String? ?? '',
      type: MessageType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => MessageType.text,
      ),
      text: data['text'] as String?,
      mediaUrl: data['mediaUrl'] as String?,
      voiceDurationSeconds: data['voiceDurationSeconds'] as int?,
      replyToMessageId: data['replyToMessageId'] as String?,
      replyToText: data['replyToText'] as String?,
      replyToSenderId: data['replyToSenderId'] as String?,
      reactions: Map<String, String>.from(
        (data['reactions'] as Map<String, dynamic>?) ?? {},
      ),
      deliveredTo: List<String>.from(data['deliveredTo'] as List? ?? []),
      seenBy: List<String>.from(data['seenBy'] as List? ?? []),
      isEdited: data['isEdited'] as bool? ?? false,
      isDeleted: data['isDeleted'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      editedAt: (data['editedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'chatId': chatId,
      'senderId': senderId,
      'type': type.name,
      'text': text,
      'mediaUrl': mediaUrl,
      'voiceDurationSeconds': voiceDurationSeconds,
      'replyToMessageId': replyToMessageId,
      'replyToText': replyToText,
      'replyToSenderId': replyToSenderId,
      'reactions': reactions,
      'deliveredTo': deliveredTo,
      'seenBy': seenBy,
      'isEdited': isEdited,
      'isDeleted': isDeleted,
      'createdAt': Timestamp.fromDate(createdAt),
      if (editedAt != null) 'editedAt': Timestamp.fromDate(editedAt!),
    };
  }
}
