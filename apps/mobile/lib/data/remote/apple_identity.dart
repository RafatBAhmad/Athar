import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// What the app sends the server after Apple confirms who the user is.
class AppleCredential {
  const AppleCredential({required this.identityToken, required this.rawNonce, this.name = ''});
  final String identityToken;

  /// The server checks the token carries this nonce's SHA-256.
  final String rawNonce;

  /// Shared by Apple on the first sign-in only.
  final String name;
}

/// Asks Apple who the user is, with the account already on the iPhone.
/// Tests replace it.
abstract class AppleIdentity {
  /// Null if the user cancelled.
  Future<AppleCredential?> signIn();
}

class SignInWithAppleIdentity implements AppleIdentity {
  static String _nonce() {
    final r = Random.secure();
    return base64UrlEncode([for (var i = 0; i < 32; i++) r.nextInt(256)]);
  }

  @override
  Future<AppleCredential?> signIn() async {
    final raw = _nonce();
    try {
      final c = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
        nonce: sha256.convert(utf8.encode(raw)).toString(),
      );
      final token = c.identityToken;
      if (token == null) return null;
      final name = [c.givenName, c.familyName].where((p) => p != null && p.isNotEmpty).join(' ');
      return AppleCredential(identityToken: token, rawNonce: raw, name: name);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      rethrow;
    }
  }
}
