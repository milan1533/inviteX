import 'package:cloud_firestore/cloud_firestore.dart';

enum FriendRequestStatus { pending, accepted, rejected }

class FriendRequestModel {
  const FriendRequestModel({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    required this.createdAt,
    this.fromUserName,
    this.fromUserPhotoUrl,
    this.toUserName,
    this.toUserPhotoUrl,
  });

  final String id;
  final String fromUserId;
  final String toUserId;
  final FriendRequestStatus status;
  final DateTime createdAt;
  final String? fromUserName;
  final String? fromUserPhotoUrl;
  final String? toUserName;
  final String? toUserPhotoUrl;

  factory FriendRequestModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return FriendRequestModel(
      id: doc.id,
      fromUserId: data['fromUserId'] as String? ?? '',
      toUserId: data['toUserId'] as String? ?? '',
      status: FriendRequestStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => FriendRequestStatus.pending,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      fromUserName: data['fromUserName'] as String?,
      fromUserPhotoUrl: data['fromUserPhotoUrl'] as String?,
      toUserName: data['toUserName'] as String?,
      toUserPhotoUrl: data['toUserPhotoUrl'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'fromUserName': fromUserName,
      'fromUserPhotoUrl': fromUserPhotoUrl,
      'toUserName': toUserName,
      'toUserPhotoUrl': toUserPhotoUrl,
    };
  }
}
