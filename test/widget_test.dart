import 'package:flutter_test/flutter_test.dart';
import 'package:invitex/core/constants/app_constants.dart';
import 'package:invitex/core/utils/invite_code_generator.dart';

void main() {
  test('invite code has correct length', () {
    final code = InviteCodeGenerator.generate('testuser', 'password123');
    expect(code.length, AppConstants.inviteCodeLength);
  });

  test('invite code uses allowed characters', () {
    final code = InviteCodeGenerator.generate('testuser', 'password123');
    for (final char in code.split('')) {
      expect(AppConstants.inviteCodeChars.contains(char), isTrue);
    }
  });
}
