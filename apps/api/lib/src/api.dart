import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'circles.dart';
import 'config.dart';
import 'identity.dart';
import 'pages.dart';
import 'sessions.dart';
import 'store.dart';

/// The HTTP API. Everything under /v1/admin needs an admin account.
class Api {
  Api({
    required this.store,
    required this.google,
    required this.apple,
    required this.sessions,
    required this.adminEmails,
    this.contactEmail = '',
    this.androidCertFingerprints = Config.defaultAndroidCertFingerprints,
    this.appleAppIds = Config.defaultAppleAppIds,
  });
  final Store store;
  final Set<String> androidCertFingerprints;
  final Set<String> appleAppIds;
  final TokenVerifier google;
  final TokenVerifier apple;
  final Sessions sessions;
  final Set<String> adminEmails;

  /// Shown on the privacy page. Set with CONTACT_EMAIL.
  final String contactEmail;

  /// Bump when the privacy policy's wording changes.
  static const privacyUpdated = '2026-12-02';

  late final circles = Circles(store.db);

  bool isAdmin(User u) => adminEmails.contains(u.email.toLowerCase());

  Map<String, Object?> _userJson(User u) => {'id': u.id, 'email': u.email, 'name': u.name, 'isAdmin': isAdmin(u)};

  Handler get handler {
    final r = Router()
      ..get('/health', (Request _) => Response.ok('ok'))
      ..get('/', (Request _) => _html(homePage()))
      ..get('/privacy', (Request _) => _html(privacyPage(contactEmail: contactEmail, updated: privacyUpdated)))
      ..post('/v1/auth/google', (Request req) => _signIn(req, google, 'idToken'))
      ..post('/v1/auth/apple', (Request req) => _signIn(req, apple, 'identityToken'))
      ..get('/v1/me', (Request req) => _withUser(req, (u) async => _json(_userJson(u))))
      ..delete('/v1/me', (Request req) => _withUser(req, (u) async {
            await store.deleteUser(u.id);
            return _json({'deleted': true});
          }))
      ..post('/v1/sync/events', (Request req) => _withUser(req, (u) async {
            final events = (await _body(req))['events'];
            if (events is! List) return _error(400, 'events must be a list');
            return _json({'added': await store.putEvents(u, events)});
          }))
      ..get('/v1/sync/events', (Request req) => _withUser(req, (u) async {
            final after = int.tryParse(req.url.queryParameters['after'] ?? '0') ?? 0;
            final page = await store.eventsAfter(u, after);
            return _json({'events': page.events, 'cursor': page.cursor, 'more': page.more});
          }))
      ..get('/v1/sync/profile', (Request req) => _withUser(req, (u) async {
            final p = await store.profile(u);
            return _json(p == null ? {'doc': null, 'updatedAt': 0} : {'doc': p.doc, 'updatedAt': p.updatedAt});
          }))
      ..put('/v1/sync/profile', (Request req) => _withUser(req, (u) async {
            final body = await _body(req);
            final p = await store.putProfile(u, body['doc'], body['updatedAt']);
            return _json({'doc': p.doc, 'updatedAt': p.updatedAt});
          }))
      // Prove to Android and iOS that this server's /c/ links belong to the
      // app, so they open it directly when it is installed.
      ..get('/.well-known/assetlinks.json', (Request _) => _json([
            {
              'relation': ['delegate_permission/common.handle_all_urls'],
              'target': {
                'namespace': 'android_app',
                'package_name': 'com.daad.athar',
                'sha256_cert_fingerprints': androidCertFingerprints.toList(),
              },
            },
          ]))
      ..get('/.well-known/apple-app-site-association', (Request _) => _json({
            'applinks': {
              'apps': <String>[],
              'details': [
                {
                  'appIDs': appleAppIds.toList(),
                  'components': [
                    {'/': '/c/*'},
                  ],
                  // Older iOS versions read these.
                  'appID': appleAppIds.first,
                  'paths': ['/c/*'],
                },
              ],
            },
          }))
      ..get('/c/<code>', (Request _, String code) async {
            final c = await circles.preview(code);
            return _html(invitePage(code: Circles.normaliseCode(code), name: c?.name, bookTitle: c?.bookTitle));
          })
      ..post('/v1/circles', (Request req) => _withUser(req, (u) async => _json(await circles.create(u, await _body(req)))))
      ..post('/v1/circles/join', (Request req) => _withUser(req, (u) async {
            final c = await circles.join(u, await _body(req));
            return c == null ? _error(404, 'no circle with this code') : _json(c);
          }))
      ..get('/v1/circles', (Request req) => _withUser(req, (u) async => _json({'circles': await circles.mine(u)})))
      ..get('/v1/circles/<id>', (Request req, String id) => _withUser(req, (u) async {
            final c = await circles.circle(u, int.tryParse(id) ?? -1);
            return c == null ? _error(404, 'not found') : _json(c);
          }))
      ..put('/v1/circles/<id>/progress', (Request req, String id) => _withUser(req, (u) async {
            final cid = int.tryParse(id) ?? -1;
            if (!await circles.setProgress(u, cid, (await _body(req))['pagesRead'])) return _error(404, 'not found');
            return _json((await circles.circle(u, cid))!);
          }))
      ..delete('/v1/circles/<id>/members/<member>', (Request req, String id, String member) => _withUser(req, (u) async {
            final m = member == 'me' ? u.id : int.tryParse(member) ?? -1;
            if (!await circles.removeMember(u, int.tryParse(id) ?? -1, m)) return _error(404, 'not found');
            return _json({'removed': true});
          }))
      ..delete('/v1/circles/<id>', (Request req, String id) => _withUser(req, (u) async {
            if (!await circles.delete(u, int.tryParse(id) ?? -1)) return _error(404, 'not found');
            return _json({'deleted': true});
          }))
      ..get('/v1/adhkar', _adhkar)
      ..put('/v1/admin/adhkar/collections/<id>', (Request req, String id) => _admin(req, (u, body) async {
            await store.putCollection(u, id, body);
            return _json({'version': await store.contentVersion()});
          }))
      ..put('/v1/admin/adhkar/items/<id>', (Request req, String id) => _admin(req, (u, body) async {
            await store.putItem(u, id, body);
            return _json({'version': await store.contentVersion()});
          }))
      ..delete('/v1/admin/adhkar/items/<id>', (Request req, String id) => _admin(req, (u, _) async {
            if (!await store.deleteItem(u, id)) return _error(404, 'not found');
            return _json({'version': await store.contentVersion()});
          }))
      ..post('/v1/admin/adhkar/collections/<id>/order', (Request req, String id) => _admin(req, (u, body) async {
            final ids = body['ids'];
            if (ids is! List) return _error(400, 'ids must be a list');
            await store.reorder(u, id, ids);
            return _json({'version': await store.contentVersion()});
          }));
    return const Pipeline().addMiddleware(_errors).addHandler(r.call);
  }

  /// Exchanges a provider's token for our session. Apple also sends the
  /// raw nonce, and on first sign-in the name the user shared.
  Future<Response> _signIn(Request req, TokenVerifier verifier, String field) async {
    final body = await _body(req);
    final token = body[field];
    if (token is! String) return _error(400, '$field is required');
    Identity who;
    try {
      who = await verifier.verify(token, rawNonce: body['nonce'] as String?);
    } on AuthException catch (e) {
      return _error(401, e.reason);
    }
    final name = body['name'];
    if (who.name.isEmpty && name is String && name.trim().isNotEmpty) {
      who = Identity(
        provider: who.provider,
        sub: who.sub,
        email: who.email,
        emailVerified: who.emailVerified,
        name: name.trim().length > 100 ? name.trim().substring(0, 100) : name.trim(),
      );
    }
    final user = await store.signIn(who);
    return _json({'token': sessions.issue(user.id), 'user': _userJson(user)});
  }

  /// The content, or 304 when the app already has this version.
  Future<Response> _adhkar(Request req) async {
    final etag = '"${await store.contentVersion()}"';
    if (req.headers['if-none-match'] == etag) return Response.notModified(headers: {'etag': etag});
    return _json(await store.adhkar(), headers: {'etag': etag, 'cache-control': 'no-cache'});
  }

  Future<Response> _withUser(Request req, Future<Response> Function(User u) f) async {
    final auth = req.headers['authorization'] ?? '';
    final id = auth.startsWith('Bearer ') ? sessions.userIdOf(auth.substring(7)) : null;
    final user = id == null ? null : await store.userById(id);
    if (user == null) return _error(401, 'sign in required');
    return f(user);
  }

  Future<Response> _admin(Request req, Future<Response> Function(User u, Map<String, Object?> body) f) =>
      _withUser(req, (u) async {
        if (!isAdmin(u)) return _error(403, 'admins only');
        return f(u, await _body(req));
      });

  static Future<Map<String, Object?>> _body(Request req) async {
    final raw = await req.readAsString();
    if (raw.trim().isEmpty) return const {};
    final v = jsonDecode(raw);
    if (v is! Map<String, Object?>) throw const InvalidInput('body must be a JSON object');
    return v;
  }

  static Response _json(Object body, {Map<String, String> headers = const {}}) => Response.ok(
        jsonEncode(body),
        headers: {'content-type': 'application/json; charset=utf-8', ...headers},
      );

  static Response _html(String body) =>
      Response.ok(body, headers: {'content-type': 'text/html; charset=utf-8'});

  static Response _error(int status, String message) => Response(
        status,
        body: jsonEncode({'error': message}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  static Handler _errors(Handler inner) => (req) async {
        try {
          return await inner(req);
        } on InvalidInput catch (e) {
          return _error(400, e.message);
        } on FormatException {
          return _error(400, 'invalid JSON');
        }
      };
}
