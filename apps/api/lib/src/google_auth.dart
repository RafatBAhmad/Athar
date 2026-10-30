import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:http/http.dart' as http;

/// Who Google says signed in.
class GoogleIdentity {
  const GoogleIdentity({required this.sub, required this.email, required this.name});
  final String sub;
  final String email;
  final String name;
}

class AuthException implements Exception {
  const AuthException(this.reason);
  final String reason;
  @override
  String toString() => 'AuthException: $reason';
}

/// Google's current signing keys, by key id.
typedef KeySource = Future<Map<String, JWTKey>> Function();

/// Fetches Google's public keys and caches them for an hour.
KeySource googleKeys({http.Client? client}) {
  Map<String, JWTKey>? cached;
  DateTime? fetchedAt;
  return () async {
    if (cached != null && DateTime.now().difference(fetchedAt!) < const Duration(hours: 1)) return cached!;
    final res = await (client ?? http.Client()).get(Uri.parse('https://www.googleapis.com/oauth2/v3/certs'));
    if (res.statusCode != 200) throw const AuthException('google keys unavailable');
    final keys = (jsonDecode(res.body)['keys'] as List).cast<Map<String, dynamic>>();
    cached = {for (final k in keys) k['kid'] as String: JWTKey.fromJWK(k)};
    fetchedAt = DateTime.now();
    return cached!;
  };
}

/// Verifies a Google ID token from the app: signed by Google with RS256,
/// issued for one of our client ids, unexpired, with a verified email.
class GoogleTokenVerifier {
  GoogleTokenVerifier({required this.clientIds, required this.keys});
  final Set<String> clientIds;
  final KeySource keys;

  static const _issuers = {'accounts.google.com', 'https://accounts.google.com'};

  Future<GoogleIdentity> verify(String idToken) async {
    final JWT unverified;
    try {
      unverified = JWT.decode(idToken);
    } catch (_) {
      throw const AuthException('malformed token');
    }
    final header = unverified.header ?? const {};
    // Fixing the algorithm stops a token from choosing a weaker one.
    if (header['alg'] != 'RS256') throw const AuthException('unexpected algorithm');
    final key = (await keys())[header['kid']];
    if (key == null) throw const AuthException('unknown key');

    final JWT jwt;
    try {
      jwt = JWT.verify(idToken, key, checkHeaderType: false);
    } on JWTExpiredException {
      throw const AuthException('expired');
    } catch (_) {
      throw const AuthException('bad signature');
    }
    final claims = jwt.payload as Map<String, dynamic>;
    if (!_issuers.contains(claims['iss'])) throw const AuthException('wrong issuer');
    final aud = claims['aud'];
    final audiences = aud is List ? aud.cast<String>() : [aud as String?];
    if (!audiences.any(clientIds.contains)) throw const AuthException('wrong audience');
    final verified = claims['email_verified'];
    if (claims['email'] is! String || !(verified == true || verified == 'true')) {
      throw const AuthException('email not verified');
    }
    return GoogleIdentity(
      sub: claims['sub'] as String,
      email: (claims['email'] as String).toLowerCase(),
      name: (claims['name'] as String?) ?? '',
    );
  }
}
