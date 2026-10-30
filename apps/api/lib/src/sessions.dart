import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

/// Our own sign-in tokens, issued after Google confirms who the user is.
class Sessions {
  Sessions(String secret, {this.lifetime = const Duration(days: 60)}) : _key = SecretKey(secret);
  final SecretKey _key;
  final Duration lifetime;

  static const _issuer = 'athar-api';

  String issue(int userId) => JWT({'uid': userId}, issuer: _issuer).sign(_key, expiresIn: lifetime);

  /// The user id in [token], or null if it is not one of ours or expired.
  int? userIdOf(String token) {
    try {
      final jwt = JWT.verify(token, _key, issuer: _issuer);
      return (jwt.payload as Map<String, dynamic>)['uid'] as int?;
    } catch (_) {
      return null;
    }
  }
}
