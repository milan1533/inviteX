import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/chat_model.dart';
import '../services/chat_service.dart';

class ChatsListProvider extends ChangeNotifier {
  ChatsListProvider({ChatService? chatService})
      : _chatService = chatService ?? ChatService();

  final ChatService _chatService;
  StreamSubscription? _chatsSubscription;

  List<ChatModel> _chats = [];
  String _searchQuery = '';

  List<ChatModel> get chats {
    if (_searchQuery.isEmpty) return _chats;
    final query = _searchQuery.toLowerCase();
    return _chats.where((chat) {
      return (chat.otherUserName ?? '').toLowerCase().contains(query) ||
          (chat.lastMessage ?? '').toLowerCase().contains(query);
    }).toList();
  }

  String get searchQuery => _searchQuery;

  void listenToChats(String userId) {
    _chatsSubscription?.cancel();
    _chatsSubscription = _chatService.watchChats(userId).listen((chats) {
      _chats = chats;
      notifyListeners();
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void dispose() {
    _chatsSubscription?.cancel();
    super.dispose();
  }
}
