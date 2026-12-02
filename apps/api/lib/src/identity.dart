import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:http/http.dart' as http;

/// Who Google or Apple says signed in.
class Identity {
  const Identity({
    required this.provider,
    required this.sub,
    required this.email,
    required this.emailVerified,
    this.name = '',
  });

  /// 'google' or 'apple'.
  final String provider;

  /// The account's stable id at the provider.
  final String sub;

  /// Lower-case. Apple may give a private relay address, or none.
  final String email;
  final bool emailVerified;
  final String name;

  /// An address that can join this account to one from the other provider.
  bool get linkable => emailVerified && email.isNotEmpty && !email.endsWith('@privaterelay.appleid.com');
}

class AuthException implements Exception {
  const AuthException(this.reason);
  final String reason;
  @override
  String toString() => 'AuthException: $reason';
}

/// A provider's current signing keys, by key id.
typedef KeySource = Future<Map<String, JWTKey>> Function();

/// Fetches a provider's public keys (JWKS) and caches them for an hour.
KeySource jwksKeys(Uri url, {http.Client? client}) {
  Map<String, JWTKey>? cached;
  DateTime? fetchedAt;
  return () async {
    if (cached != null && DateTime.now().difference(fetchedAt!) < const Duration(hours: 1)) return cached!;
    final res = await (client ?? http.Client()).get(url);
    if (res.statusCode != 200) throw const AuthException('provider keys unavailable');
    final keys = (jsonDecode(res.body)['keys'] as List).cast<Map<String, dynamic>>();
    cached = {for (final k in keys) k['kid'] as String: JWTKey.fromJWK(k)};
    fetchedAt = DateTime.now();
    return cached!;
  };
}

final googleKeys = Uri.parse('https://www.googleapis.com/oauth2/v3/certs');
final appleKeys = Uri.parse('https://appleid.apple.com/auth/keys');

/// Verifies ID tokens from one provider: signed with its key using RS256,
/// issued by it for one of our client ids, and unexpired.
class TokenVerifier {
  TokenVerifier._(this.provider, this.issuers, this.clientIds, this.keys,
      {this.requireNonce = false, this.requireVerifiedEmail = false});

  /// Google ID tokens; [clientIds] are the web client and the iOS client.
  factory TokenVerifier.google({required Set<String> clientIds, required KeySource keys}) =>
      TokenVerifier._('google', const {'accounts.google.com', 'https://accounts.google.com'}, clientIds, keys,
          requireVerifiedEmail: true);

  /// Apple identity tokens; [clientIds] is the app's bundle id. A nonce is
  /// required, so a token cannot be replayed.
  factory TokenVerifier.apple({required Set<String> clientIds, required KeySource keys}) =>
      TokenVerifier._('apple', const {'https://appleid.apple.com'}, clientIds, keys, requireNonce: true);

  final String provider;
  final Set<String> issuers;
  final Set<String> clientIds;
  final KeySource keys;
  final bool requireNonce;

  /// Google accounts must have a verified email; Apple accounts are known by
  /// their id and may share no email at all.
  final bool requireVerifiedEmail;

  /// [rawNonce] is what the app generated; the token carries its SHA-256.
  Future<Identity> verify(String token, {String? rawNonce}) async {
    if (clientIds.isEmpty) throw AuthException('$provider sign-in is not configured');
    final JWT unverified;
    try {
      unverified = JWT.decode(token);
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
      jwt = JWT.verify(token, key, checkHeaderType: false);
    } on JWTExpiredException {
      throw const AuthException('expired');
    } catch (_) {
      throw const AuthException('bad signature');
    }
    final claims = jwt.payload as Map<String, dynamic>;
    if (!issuers.contains(claims['iss'])) throw const AuthException('wrong issuer');
    final aud = claims['aud'];
    final audiences = aud is List ? aud.cast<String>() : [aud as String?];
    if (!audiences.any(clientIds.contains)) throw const AuthException('wrong audience');
    if (requireNonce) {
      if (rawNonce == null || claims['nonce'] != sha256.convert(utf8.encode(rawNonce)).toString()) {
        throw const AuthException('bad nonce');
      }
    }
    final verified = claims['email_verified'];
    final emailVerified = verified == true || verified == 'true';
    if (requireVerifiedEmail && (claims['email'] is! String || !emailVerified)) {
      throw const AuthException('email not verified');
    }
    return Identity(
      provider: provider,
      sub: claims['sub'] as String,
      email: ((claims['email'] as String?) ?? '').toLowerCase(),
      emailVerified: emailVerified,
      name: (claims['name'] as String?) ?? '',
    );
  }
}
