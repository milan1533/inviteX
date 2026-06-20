import 'dart:math';

import '../constants/app_constants.dart';

class InviteCodeGenerator {
  InviteCodeGenerator._();

  static String generate(String username, String password) {
    // Deterministic hash based on username and password
    int hash = 0;
    final input = (username.trim().toLowerCase() + password).codeUnits;
    for (final char in input) {
      hash = (hash * 31 + char) & 0x7FFFFFFF;
    }

    final random = Random(hash);
    final buffer = StringBuffer();
    for (var i = 0; i < AppConstants.inviteCodeLength; i++) {
      final index = random.nextInt(AppConstants.inviteCodeChars.length);
      buffer.write(AppConstants.inviteCodeChars[index]);
    }
    return buffer.toString();
  }
}
