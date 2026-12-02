import 'dart:io';

/// Settings read from the environment (Railway variables in production).
class Config {
  Config({
    required this.databaseUrl,
    required this.sessionSecret,
    required this.googleClientIds,
    this.appleClientIds = const {},
    required this.adminEmails,
    this.contactEmail = '',
    this.port = 8080,
    this.androidCertFingerprints = defaultAndroidCertFingerprints,
    this.appleAppIds = defaultAppleAppIds,
  });

  /// The upload key's SHA-256. Google Play's app signing key is added with
  /// ANDROID_CERT_SHA256 once the app is on Play.
  static const defaultAndroidCertFingerprints = {
    '09:3F:15:45:3A:62:E1:9F:C6:84:C8:B6:9C:01:37:9C:3B:4D:E1:62:13:59:52:21:97:FB:51:44:EF:8E:10:21',
  };
  static const defaultAppleAppIds = {'8NUQAGMTWT.com.daad.athar'};

  /// Signing certificates of the Android app allowed to open this server's
  /// circle links (`/.well-known/assetlinks.json`).
  final Set<String> androidCertFingerprints;

  /// Team-prefixed iOS app ids allowed to open them (apple-app-site-association).
  final Set<String> appleAppIds;

  /// postgres://user:pass@host:port/db, as Railway's Postgres provides it.
  final String databaseUrl;

  /// Signs session tokens. Long and random; changing it signs everyone out.
  final String sessionSecret;

  /// OAuth client ids whose Google ID tokens are accepted (the web client
  /// the app asks tokens for, and the iOS client).
  final Set<String> googleClientIds;

  /// Bundle ids whose Apple identity tokens are accepted. Empty disables
  /// Sign in with Apple.
  final Set<String> appleClientIds;

  /// Accounts that may edit shared content. Lower-case.
  final Set<String> adminEmails;

  /// Shown on the privacy page for account deletion and questions.
  final String contactEmail;
  final int port;

  factory Config.fromEnvironment([Map<String, String>? env]) {
    final e = env ?? Platform.environment;
    String need(String k) {
      final v = e[k];
      if (v == null || v.trim().isEmpty) throw StateError('Missing environment variable $k');
      return v.trim();
    }

    Set<String> list(String k) =>
        {for (final s in (e[k] ?? '').split(',')) if (s.trim().isNotEmpty) s.trim().toLowerCase()};

    final secret = need('SESSION_SECRET');
    if (secret.length < 32) throw StateError('SESSION_SECRET must be at least 32 characters');
    return Config(
      databaseUrl: need('DATABASE_URL'),
      sessionSecret: secret,
      googleClientIds: {for (final s in need('GOOGLE_CLIENT_IDS').split(',')) if (s.trim().isNotEmpty) s.trim()},
      appleClientIds: {for (final s in (e['APPLE_CLIENT_IDS'] ?? '').split(',')) if (s.trim().isNotEmpty) s.trim()},
      adminEmails: list('ADMIN_EMAILS'),
      contactEmail: (e['CONTACT_EMAIL'] ?? '').trim(),
      port: int.tryParse(e['PORT'] ?? '') ?? 8080,
      // Extra fingerprints are added to the upload key's, not instead of it.
      androidCertFingerprints: {
        ...defaultAndroidCertFingerprints,
        for (final s in (e['ANDROID_CERT_SHA256'] ?? '').split(',')) if (s.trim().isNotEmpty) s.trim().toUpperCase(),
      },
    );
  }
}
