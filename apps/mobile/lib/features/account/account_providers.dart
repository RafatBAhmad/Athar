import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/remote/apple_identity.dart';
import '../../data/remote/google_identity.dart';
import '../../data/remote/remote_api.dart';
import '../../data/remote/remote_config.dart';
import '../../data/remote/token_store.dart';
import '../../domain/adhkar/adhkar.dart';

final remoteConfigProvider = Provider((ref) => RemoteConfig.fromEnvironment);

/// The server, or null in builds made without one.
final remoteApiProvider = Provider<RemoteApi?>((ref) {
  final c = ref.watch(remoteConfigProvider);
  return c.enabled ? HttpRemoteApi(c.apiUrl) : null;
});

final googleIdentityProvider = Provider<GoogleIdentity?>((ref) {
  final c = ref.watch(remoteConfigProvider);
  return c.enabled ? GoogleSignInIdentity(c.googleServerClientId) : null;
});

/// Sign in with Apple, offered on iPhone only: on Android it would need a
/// web page, and Google covers it there.
final appleIdentityProvider = Provider<AppleIdentity?>((ref) {
  final c = ref.watch(remoteConfigProvider);
  return c.enabled && Platform.isIOS ? SignInWithAppleIdentity() : null;
});

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

/// The signed-in account and its session token.
class Session {
  const Session(this.token, this.account);
  final String token;
  final Account account;
}

/// Who is signed in, if anyone. The account is cached so the app knows it
/// offline; the server is asked again in the background.
class SessionNotifier extends AsyncNotifier<Session?> {
  static const _kAccount = 'account.cached';

  @override
  Future<Session?> build() async {
    final token = await ref.read(tokenStoreProvider).read();
    final cached = ref.read(sharedPreferencesProvider).getString(_kAccount);
    if (token == null || cached == null) return null;
    final session = Session(token, Account.fromJson(jsonDecode(cached) as Map<String, Object?>));
    unawaited(_recheck(session));
    return session;
  }

  /// Picks up role changes, and signs out if the server no longer knows us.
  Future<void> _recheck(Session s) async {
    final api = ref.read(remoteApiProvider);
    if (api == null) return;
    try {
      final account = await api.me(s.token);
      await _save(Session(s.token, account));
    } on RemoteException catch (e) {
      if (e.unauthorized) await signOut();
    } catch (_) {
      // Offline: keep the cached account.
    }
  }

  /// Returns false if the user cancelled the Google dialog.
  Future<bool> signIn() async {
    final api = ref.read(remoteApiProvider), google = ref.read(googleIdentityProvider);
    if (api == null || google == null) return false;
    final idToken = await google.idToken();
    if (idToken == null) return false;
    final (token, account) = await api.signInWithGoogle(idToken);
    await _save(Session(token, account));
    return true;
  }

  /// Returns false if the user cancelled the Apple sheet.
  Future<bool> signInWithApple() async {
    final api = ref.read(remoteApiProvider), apple = ref.read(appleIdentityProvider);
    if (api == null || apple == null) return false;
    final c = await apple.signIn();
    if (c == null) return false;
    final (token, account) = await api.signInWithApple(c.identityToken, c.rawNonce, c.name);
    await _save(Session(token, account));
    return true;
  }

  /// Deletes the account and everything synced to it, then signs out.
  /// What is on this phone stays.
  Future<void> deleteAccount() async {
    final api = ref.read(remoteApiProvider), s = state.value;
    if (api == null || s == null) return;
    await api.deleteAccount(s.token);
    await signOut();
  }

  Future<void> signOut() async {
    await ref.read(googleIdentityProvider)?.signOut();
    await ref.read(tokenStoreProvider).write(null);
    await ref.read(sharedPreferencesProvider).remove(_kAccount);
    state = const AsyncData(null);
  }

  Future<void> _save(Session s) async {
    await ref.read(tokenStoreProvider).write(s.token);
    await ref.read(sharedPreferencesProvider).setString(_kAccount, jsonEncode(s.account.toJson()));
    state = AsyncData(s);
  }
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, Session?>(SessionNotifier.new);

/// Whether the signed-in account may edit shared content.
final isAdminProvider = Provider<bool>((ref) => ref.watch(sessionProvider).value?.account.isAdmin ?? false);

/// The shared adhkar, from the local copy first and then the server when
/// it has something newer. Works offline once fetched.
class AdhkarNotifier extends AsyncNotifier<AdhkarContent> {
  static const _kContent = 'adhkar.cache';
  static const _kEtag = 'adhkar.etag';

  @override
  Future<AdhkarContent> build() async {
    final raw = ref.read(sharedPreferencesProvider).getString(_kContent);
    unawaited(refresh());
    return raw == null ? AdhkarContent.empty : AdhkarContent.fromJson(jsonDecode(raw) as Map<String, Object?>);
  }

  /// Fetches newer content, if any. Quietly keeps the local copy offline.
  Future<void> refresh({bool force = false}) async {
    final api = ref.read(remoteApiProvider);
    if (api == null) return;
    final prefs = ref.read(sharedPreferencesProvider);
    try {
      final fresh = await api.adhkar(etag: force ? null : prefs.getString(_kEtag));
      if (fresh == null) return;
      final (content, etag) = fresh;
      await prefs.setString(_kContent, jsonEncode(content.toJson()));
      await prefs.setString(_kEtag, etag);
      state = AsyncData(content);
    } catch (_) {
      if (force) rethrow;
    }
  }
}

final adhkarProvider = AsyncNotifierProvider<AdhkarNotifier, AdhkarContent>(AdhkarNotifier.new);

/// Content edits by the admin. Each one is sent to the server, then the
/// local copy is refreshed so the change shows at once.
class AdminActions {
  AdminActions(this._ref);
  final Ref _ref;

  Future<void> _run(Future<void> Function(RemoteApi api, String token) f) async {
    final api = _ref.read(remoteApiProvider);
    final session = _ref.read(sessionProvider).value;
    if (api == null || session == null) throw const RemoteException(401, 'sign in required');
    await f(api, session.token);
    await _ref.read(adhkarProvider.notifier).refresh(force: true);
  }

  Future<void> putDhikr(Dhikr d) => _run((api, t) => api.putDhikr(t, d));
  Future<void> deleteDhikr(String id) => _run((api, t) => api.deleteDhikr(t, id));
  Future<void> reorder(String collection, List<String> ids) => _run((api, t) => api.reorder(t, collection, ids));
  Future<void> putCollection(AdhkarCollection c) => _run((api, t) => api.putCollection(t, c));
}

final adminActionsProvider = Provider(AdminActions.new);
