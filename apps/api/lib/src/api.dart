import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'google_auth.dart';
import 'pages.dart';
import 'sessions.dart';
import 'store.dart';

/// The HTTP API. Everything under /v1/admin needs an admin account.
class Api {
  Api({
    required this.store,
    required this.google,
    required this.sessions,
    required this.adminEmails,
    this.contactEmail = '',
  });
  final Store store;
  final GoogleTokenVerifier google;
  final Sessions sessions;
  final Set<String> adminEmails;

  /// Shown on the privacy page. Set with CONTACT_EMAIL.
  final String contactEmail;

  /// Bump when the privacy policy's wording changes.
  static const privacyUpdated = '2026-12-02';

  bool isAdmin(User u) => adminEmails.contains(u.email.toLowerCase());

  Map<String, Object?> _userJson(User u) => {'id': u.id, 'email': u.email, 'name': u.name, 'isAdmin': isAdmin(u)};

  Handler get handler {
    final r = Router()
      ..get('/health', (Request _) => Response.ok('ok'))
      ..get('/', (Request _) => _html(homePage()))
      ..get('/privacy', (Request _) => _html(privacyPage(contactEmail: contactEmail, updated: privacyUpdated)))
      ..post('/v1/auth/google', _signIn)
      ..get('/v1/me', (Request req) => _withUser(req, (u) async => _json(_userJson(u))))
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

  Future<Response> _signIn(Request req) async {
    final body = await _body(req);
    final token = body['idToken'];
    if (token is! String) return _error(400, 'idToken is required');
    final GoogleIdentity who;
    try {
      who = await google.verify(token);
    } on AuthException catch (e) {
      return _error(401, e.reason);
    }
    final user = await store.upsertGoogleUser(sub: who.sub, email: who.email, name: who.name);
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
