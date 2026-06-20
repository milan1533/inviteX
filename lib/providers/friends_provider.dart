import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/friend_request_model.dart';
import '../models/user_model.dart';
import '../services/friend_service.dart';

class FriendsProvider extends ChangeNotifier {
  FriendsProvider({FriendService? friendService})
      : _friendService = friendService ?? FriendService();

  final FriendService _friendService;
  StreamSubscription? _friendsSubscription;
  StreamSubscription? _incomingSubscription;
  StreamSubscription? _outgoingSubscription;

  List<UserModel> _friends = [];
  List<FriendRequestModel> _incomingRequests = [];
  List<FriendRequestModel> _outgoingRequests = [];
  UserModel? _previewUser;
  bool _isLoading = false;
  String? _error;

  List<UserModel> get friends => _friends;
  List<FriendRequestModel> get incomingRequests => _incomingRequests;
  List<FriendRequestModel> get outgoingRequests => _outgoingRequests;
  UserModel? get previewUser => _previewUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get pendingRequestCount => _incomingRequests.length;

  void listenToFriends(String userId) {
    _friendsSubscription?.cancel();
    _friendsSubscription = _friendService.watchFriends(userId).listen((friends) {
      _friends = friends;
      notifyListeners();
    });
  }

  void listenToRequests(String userId) {
    _incomingSubscription?.cancel();
    _incomingSubscription =
        _friendService.watchIncomingRequests(userId).listen((requests) {
      _incomingRequests = requests;
      notifyListeners();
    });

    _outgoingSubscription?.cancel();
    _outgoingSubscription =
        _friendService.watchOutgoingRequests(userId).listen((requests) {
      _outgoingRequests = requests;
      notifyListeners();
    });
  }

  Future<void> lookupInviteCode(String code) async {
    _isLoading = true;
    _error = null;
    _previewUser = null;
    notifyListeners();

    try {
      _previewUser = await _friendService.lookupByInviteCode(code);
      if (_previewUser == null) {
        _error = 'Invalid invite code';
      }
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendFriendRequest(UserModel fromUser, UserModel toUser) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _friendService.sendFriendRequest(
        fromUser: fromUser,
        toUser: toUser,
      );
      _previewUser = null;
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> acceptRequest(
    String requestId,
    UserModel currentUser,
    UserModel otherUser,
  ) async {
    await _friendService.acceptFriendRequest(
      requestId,
      currentUser,
      otherUser,
    );
  }

  Future<void> rejectRequest(String requestId) async {
    await _friendService.rejectFriendRequest(requestId);
  }

  void clearPreview() {
    _previewUser = null;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _friendsSubscription?.cancel();
    _incomingSubscription?.cancel();
    _outgoingSubscription?.cancel();
    super.dispose();
  }
}
