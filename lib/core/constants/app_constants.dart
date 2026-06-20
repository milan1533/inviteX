class AppConstants {
  AppConstants._();

  static const String appName = 'InviteX';
  static const int inviteCodeLength = 6;
  static const int maxDisplayNameLength = 30;
  static const int maxMessageLength = 2000;
  static const Duration typingTimeout = Duration(seconds: 3);
  static const Duration onlineThreshold = Duration(minutes: 2);

  static const List<String> inviteCodeChars = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K',
    'L', 'M', 'N', 'P', 'Q', 'R', 'S', 'T', 'U', 'V',
    'W', 'X', 'Y', 'Z', '2', '3', '4', '5', '6', '7',
    '8', '9',
  ];
}
