import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    required this.displayName,
    required this.password,
    required this.inviteCode,
    this.photoUrl,
    this.isOnline = false,
    this.lastSeen,
    this.fcmToken,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String displayName;
  final String password;
  final String inviteCode;
  final String? photoUrl;
  final bool isOnline;
  final DateTime? lastSeen;
  final String? fcmToken;
  final DateTime createdAt;

  UserModel copyWith({
    String? id,
    String? username,
    String? displayName,
    String? password,
    String? inviteCode,
    String? photoUrl,
    bool? isOnline,
    DateTime? lastSeen,
    String? fcmToken,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      password: password ?? this.password,
      inviteCode: inviteCode ?? this.inviteCode,
      photoUrl: photoUrl ?? this.photoUrl,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      username: data['username'] as String? ?? '',
      displayName: data['displayName'] as String? ?? 'User',
      password: data['password'] as String? ?? '',
      inviteCode: data['inviteCode'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      isOnline: data['isOnline'] as bool? ?? false,
      lastSeen: (data['lastSeen'] as Timestamp?)?.toDate(),
      fcmToken: data['fcmToken'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      'displayName': displayName,
      'password': password,
      'inviteCode': inviteCode,
      'photoUrl': photoUrl,
      'isOnline': isOnline,
      'lastSeen': lastSeen != null ? Timestamp.fromDate(lastSeen!) : null,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
