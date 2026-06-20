import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/messaging_service.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthService? authService,
    UserService? userService,
    StorageService? storageService,
    MessagingService? messagingService,
  })  : _authService = authService ?? AuthService(),
        _userService = userService ?? UserService(),
        _storageService = storageService ?? StorageService(),
        _messagingService = messagingService ?? MessagingService();

  final AuthService _authService;
  final UserService _userService;
  final StorageService _storageService;
  final MessagingService _messagingService;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _error;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get error => _error;

  Future<void> initialize() async {
    _setStatus(AuthStatus.loading);
    _error = null;

    try {
      final user = await _authService.autoLogin();
      if (user == null) {
        _setStatus(AuthStatus.unauthenticated);
        return;
      }

      _currentUser = user;
      await _initializeMessaging(user.id);
      _setStatus(AuthStatus.authenticated);
    } catch (e) {
      _error = e.toString();
      await _authService.clearSession();
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _setStatus(AuthStatus.loading);
    _error = null;

    try {
      _currentUser = await _authService.login(
        username: username,
        password: password,
      );
      await _initializeMessaging(_currentUser!.id);
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }

  Future<bool> register({
    required String displayName,
    required String username,
    required String password,
  }) async {
    _setStatus(AuthStatus.loading);
    _error = null;

    try {
      _currentUser = await _authService.register(
        displayName: displayName,
        username: username,
        password: password,
      );
      await _initializeMessaging(_currentUser!.id);
      _setStatus(AuthStatus.authenticated);
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _setStatus(AuthStatus.unauthenticated);
      return false;
    }
  }

  Future<void> updateProfile({
    String? displayName,
    File? photoFile,
  }) async {
    if (_currentUser == null) return;

    try {
      _currentUser = await _userService.updateUserProfile(
        userId: _currentUser!.id,
        displayName: displayName,
        photoFile: photoFile,
        uploadPhoto: _storageService.uploadProfilePhoto,
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    final userId = _currentUser?.id;
    await _authService.logout(userId);
    _currentUser = null;
    _setStatus(AuthStatus.unauthenticated);
  }

  Future<void> setOnlineStatus(bool isOnline) async {
    if (_currentUser == null) return;
    try {
      await _userService.setOnlineStatus(_currentUser!.id, isOnline);
      _currentUser = _currentUser!.copyWith(
        isOnline: isOnline,
        lastSeen: DateTime.now(),
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating online status: $e');
    }
  }

  Future<void> _initializeMessaging(String userId) async {
    await _messagingService.initialize(
      onTokenRefresh: (token) async {
        if (token != null) {
          await _userService.updateFcmToken(userId, token);
        }
      },
    );
  }

  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
