import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_paths.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class UserService {
  UserService();

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseService.firestore.collection(FirestorePaths.users);

  Future<UserModel?> getUser(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> watchUser(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<UserModel?> getUserByInviteCode(String inviteCode) async {
    final normalized = inviteCode.trim().toUpperCase();
    final codeDoc = await FirebaseService.firestore
        .collection(FirestorePaths.inviteCodes)
        .doc(normalized)
        .get();
    if (!codeDoc.exists) return null;
    final userId = codeDoc.data()?['userId'] as String?;
    if (userId == null) return null;
    return getUser(userId);
  }

  Future<UserModel> updateUserProfile({
    required String userId,
    String? displayName,
    File? photoFile,
    Future<String> Function(File file, String userId)? uploadPhoto,
  }) async {
    final current = await getUser(userId);
    if (current == null) {
      throw Exception('User not found');
    }

    String? photoUrl = current.photoUrl;
    if (photoFile != null && uploadPhoto != null) {
      photoUrl = await uploadPhoto(photoFile, userId);
    }

    final updated = current.copyWith(
      displayName: displayName?.trim() ?? current.displayName,
      photoUrl: photoUrl,
    );

    await _users.doc(userId).update({
      'displayName': updated.displayName,
      'photoUrl': updated.photoUrl,
    });
    return updated;
  }

  Future<void> setOnlineStatus(String userId, bool isOnline) async {
    await _users.doc(userId).update({
      'isOnline': isOnline,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateFcmToken(String userId, String? token) async {
    await _users.doc(userId).update({'fcmToken': token});
  }
}
