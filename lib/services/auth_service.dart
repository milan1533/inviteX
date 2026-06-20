import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/firestore_paths.dart';
import '../core/utils/invite_code_generator.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class AuthService {
  AuthService();

  static const String _prefUserIdKey = 'user_id';

  final _uuid = const Uuid();

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseService.firestore.collection(FirestorePaths.users);

  CollectionReference<Map<String, dynamic>> get _usernames =>
      FirebaseService.firestore.collection(FirestorePaths.usernames);

  CollectionReference<Map<String, dynamic>> get _inviteCodes =>
      FirebaseService.firestore.collection(FirestorePaths.inviteCodes);

  Future<String?> getSavedUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefUserIdKey);
  }

  Future<void> _saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefUserIdKey, userId);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefUserIdKey);
  }

  Future<UserModel?> getUserById(String userId) async {
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<UserModel?> getUserByUsername(String username) async {
    final normalized = username.trim().toLowerCase();
    final usernameDoc = await _usernames.doc(normalized).get();
    if (!usernameDoc.exists) return null;

    final userId = usernameDoc.data()?['userId'] as String?;
    if (userId == null) return null;

    return getUserById(userId);
  }

  Future<UserModel> register({
    required String displayName,
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final trimmedDisplayName = displayName.trim();

    if (trimmedDisplayName.isEmpty) {
      throw Exception('Display name is required');
    }
    if (normalizedUsername.length < 3) {
      throw Exception('Username must be at least 3 characters');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    final existing = await _usernames.doc(normalizedUsername).get();
    if (existing.exists) {
      throw Exception('Username already taken');
    }

    final userId = _uuid.v4();
    final inviteCode = InviteCodeGenerator.generate(normalizedUsername, password);

    // Verify uniqueness (extremely unlikely to collide but safe to check)
    final existingCode = await _inviteCodes.doc(inviteCode).get();
    if (existingCode.exists) {
      final existingUserId = existingCode.data()?['userId'] as String?;
      if (existingUserId != userId) {
        // This is a rare collision between two different users
        throw Exception('A system error occurred during registration. Please try a different username.');
      }
    }

    final user = UserModel(
      id: userId,
      username: normalizedUsername,
      displayName: trimmedDisplayName,
      password: password,
      inviteCode: inviteCode,
      isOnline: true,
      lastSeen: DateTime.now(),
      createdAt: DateTime.now(),
    );

    final batch = FirebaseService.firestore.batch();
    batch.set(_users.doc(userId), user.toFirestore());
    batch.set(_usernames.doc(normalizedUsername), {'userId': userId});
    batch.set(_inviteCodes.doc(inviteCode), {'userId': userId});
    await batch.commit();

    await _saveUserId(userId);
    return user;
  }

  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final user = await getUserByUsername(username);
    if (user == null || user.password != password) {
      throw Exception('Invalid credentials');
    }

    await _users.doc(user.id).update({
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
    });

    await _saveUserId(user.id);
    return user.copyWith(isOnline: true, lastSeen: DateTime.now());
  }

  Future<UserModel?> autoLogin() async {
    final userId = await getSavedUserId();
    if (userId == null) return null;

    final user = await getUserById(userId);
    if (user == null) {
      await clearSession();
      return null;
    }

    await _users.doc(user.id).update({
      'isOnline': true,
      'lastSeen': FieldValue.serverTimestamp(),
    });

    return user.copyWith(isOnline: true, lastSeen: DateTime.now());
  }

  Future<void> logout(String? userId) async {
    if (userId != null) {
      await _users.doc(userId).update({
        'isOnline': false,
        'lastSeen': FieldValue.serverTimestamp(),
      });
    }
    await clearSession();
  }
}
