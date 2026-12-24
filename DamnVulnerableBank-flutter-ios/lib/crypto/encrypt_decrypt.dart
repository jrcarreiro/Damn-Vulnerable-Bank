import 'dart:convert';

/// Repeating XOR with secret `amazing`, then Base64.
/// Matches Android `EncryptDecrypt` with `Base64` flags `0`.
class EncryptDecrypt {
  static const String secret = 'amazing';

  static String operate(String input) {
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final xorVal = input.codeUnitAt(i) ^ secret.codeUnitAt(i % secret.length);
      buffer.writeCharCode(xorVal);
    }
    return buffer.toString();
  }

  static String encrypt(String input) {
    final xor = operate(input);
    return base64.encode(utf8.encode(xor));
  }

  static String decrypt(String input) {
    final decoded = utf8.decode(base64.decode(input));
    return operate(decoded);
  }
}
