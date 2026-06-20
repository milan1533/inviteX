class ChatIdUtils {
  ChatIdUtils._();

  static String generate(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }

  static String otherParticipantId(
    List<String> participants,
    String currentUserId,
  ) {
    return participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => participants.first,
    );
  }
}
