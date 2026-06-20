import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  const ChatModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = const {},
    this.otherUserName,
    this.otherUserPhotoUrl,
    this.otherUserId,
    this.otherUserOnline = false,
  });

  final String id;
  final List<String> participants;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final Map<String, int> unreadCount;
  final String? otherUserName;
  final String? otherUserPhotoUrl;
  final String? otherUserId;
  final bool otherUserOnline;

  int unreadFor(String userId) => unreadCount[userId] ?? 0;

  ChatModel copyWith({
    String? id,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageAt,
    Map<String, int>? unreadCount,
    String? otherUserName,
    String? otherUserPhotoUrl,
    String? otherUserId,
    bool? otherUserOnline,
  }) {
    return ChatModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserPhotoUrl: otherUserPhotoUrl ?? this.otherUserPhotoUrl,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserOnline: otherUserOnline ?? this.otherUserOnline,
    );
  }

  factory ChatModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    final unreadRaw = data['unreadCount'] as Map<String, dynamic>? ?? {};
    return ChatModel(
      id: doc.id,
      participants: List<String>.from(data['participants'] as List? ?? []),
      lastMessage: data['lastMessage'] as String?,
      lastMessageAt: (data['lastMessageAt'] as Timestamp?)?.toDate(),
      unreadCount: unreadRaw.map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageAt':
          lastMessageAt != null ? Timestamp.fromDate(lastMessageAt!) : null,
      'unreadCount': unreadCount,
    };
  }
}
