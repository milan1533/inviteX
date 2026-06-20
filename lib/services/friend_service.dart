import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_paths.dart';
import '../core/utils/chat_id_utils.dart';
import '../models/friend_request_model.dart';
import '../models/user_model.dart';
import 'chat_service.dart';
import 'firebase_service.dart';
import 'user_service.dart';

class FriendService {
  FriendService({
    UserService? userService,
    ChatService? chatService,
  })  : _userService = userService ?? UserService(),
        _chatService = chatService ?? ChatService();

  final UserService _userService;
  final ChatService _chatService;

  CollectionReference<Map<String, dynamic>> get _requests =>
      FirebaseService.firestore.collection(FirestorePaths.friendRequests);

  CollectionReference<Map<String, dynamic>> get _friendships =>
      FirebaseService.firestore.collection(FirestorePaths.friendships);

  Future<UserModel?> lookupByInviteCode(String code) {
    return _userService.getUserByInviteCode(code);
  }

  Future<bool> areFriends(String userId1, String userId2) async {
    final friendshipId = ChatIdUtils.generate(userId1, userId2);
    final doc = await _friendships.doc(friendshipId).get();
    return doc.exists;
  }

  Future<bool> hasPendingRequest(String fromUserId, String toUserId) async {
    final snapshot = await _requests
        .where('fromUserId', isEqualTo: fromUserId)
        .where('toUserId', isEqualTo: toUserId)
        .where('status', isEqualTo: FriendRequestStatus.pending.name)
        .limit(1)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> sendFriendRequest({
    required UserModel fromUser,
    required UserModel toUser,
  }) async {
    if (fromUser.id == toUser.id) {
      throw Exception('You cannot add yourself');
    }

    if (await areFriends(fromUser.id, toUser.id)) {
      throw Exception('Already friends');
    }

    if (await hasPendingRequest(fromUser.id, toUser.id)) {
      throw Exception('Friend request already sent');
    }

    final reversePending = await _requests
        .where('fromUserId', isEqualTo: toUser.id)
        .where('toUserId', isEqualTo: fromUser.id)
        .where('status', isEqualTo: FriendRequestStatus.pending.name)
        .limit(1)
        .get();

    if (reversePending.docs.isNotEmpty) {
      await acceptFriendRequest(
        reversePending.docs.first.id,
        fromUser,
        toUser,
      );
      return;
    }

    final request = FriendRequestModel(
      id: '',
      fromUserId: fromUser.id,
      toUserId: toUser.id,
      status: FriendRequestStatus.pending,
      createdAt: DateTime.now(),
      fromUserName: fromUser.displayName,
      fromUserPhotoUrl: fromUser.photoUrl,
      toUserName: toUser.displayName,
      toUserPhotoUrl: toUser.photoUrl,
    );

    await _requests.add(request.toFirestore());
  }

  Stream<List<FriendRequestModel>> watchIncomingRequests(String userId) {
    return _requests
        .where('toUserId', isEqualTo: userId)
        .where('status', isEqualTo: FriendRequestStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(FriendRequestModel.fromFirestore)
              .toList(),
        );
  }

  Stream<List<FriendRequestModel>> watchOutgoingRequests(String userId) {
    return _requests
        .where('fromUserId', isEqualTo: userId)
        .where('status', isEqualTo: FriendRequestStatus.pending.name)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(FriendRequestModel.fromFirestore)
              .toList(),
        );
  }

  Future<void> acceptFriendRequest(
    String requestId,
    UserModel currentUser,
    UserModel otherUser,
  ) async {
    final friendshipId = ChatIdUtils.generate(currentUser.id, otherUser.id);
    final batch = FirebaseService.firestore.batch();

    batch.update(_requests.doc(requestId), {
      'status': FriendRequestStatus.accepted.name,
    });

    batch.set(_friendships.doc(friendshipId), {
      'participants': [currentUser.id, otherUser.id],
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
    await _chatService.getOrCreateChat(currentUser.id, otherUser.id);
  }

  Future<void> rejectFriendRequest(String requestId) async {
    await _requests.doc(requestId).update({
      'status': FriendRequestStatus.rejected.name,
    });
  }

  Future<List<UserModel>> getFriends(String userId) async {
    final snapshot = await _friendships
        .where('participants', arrayContains: userId)
        .get();

    final friends = <UserModel>[];
    for (final doc in snapshot.docs) {
      final participants =
          List<String>.from(doc.data()['participants'] as List? ?? []);
      final friendId = participants.firstWhere(
        (id) => id != userId,
        orElse: () => '',
      );
      if (friendId.isEmpty) continue;
      final friend = await _userService.getUser(friendId);
      if (friend != null) friends.add(friend);
    }
    return friends;
  }

  Stream<List<UserModel>> watchFriends(String userId) {
    return _friendships
        .where('participants', arrayContains: userId)
        .snapshots()
        .asyncMap((snapshot) async {
      final friends = <UserModel>[];
      for (final doc in snapshot.docs) {
        final participants =
            List<String>.from(doc.data()['participants'] as List? ?? []);
        final friendId = participants.firstWhere(
          (id) => id != userId,
          orElse: () => '',
        );
        if (friendId.isEmpty) continue;
        final friend = await _userService.getUser(friendId);
        if (friend != null) friends.add(friend);
      }
      return friends;
    });
  }
}
