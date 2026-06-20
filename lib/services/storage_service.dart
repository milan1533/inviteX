import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import 'firebase_service.dart';

class StorageService {
  StorageService();

  Future<String> uploadProfilePhoto(File file, String userId) async {
    final ref = FirebaseService.storage
        .ref()
        .child('profile_photos')
        .child('$userId.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  Future<String> uploadChatImage(File file, String chatId, String messageId) async {
    final ref = FirebaseService.storage
        .ref()
        .child('chat_images')
        .child(chatId)
        .child('$messageId.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  Future<String> uploadVoiceMessage(
    File file,
    String chatId,
    String messageId,
  ) async {
    final ref = FirebaseService.storage
        .ref()
        .child('voice_messages')
        .child(chatId)
        .child('$messageId.m4a');
    await ref.putFile(file, SettableMetadata(contentType: 'audio/m4a'));
    return ref.getDownloadURL();
  }
}
