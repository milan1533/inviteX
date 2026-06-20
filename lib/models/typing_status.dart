class TypingStatus {
  const TypingStatus({
    required this.userId,
    required this.isTyping,
    required this.updatedAt,
  });

  final String userId;
  final bool isTyping;
  final DateTime updatedAt;
}
