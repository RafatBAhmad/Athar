import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/adhkar/adhkar.dart';
import '../../domain/books/circles.dart';

/// The signed-in account, as the server describes it.
class Account {
  const Account({required this.id, required this.email, required this.name, required this.isAdmin});
  final int id;
  final String email;
  final String name;

  /// May edit shared content such as the adhkar.
  final bool isAdmin;

  factory Account.fromJson(Map<String, Object?> j) => Account(
        id: j['id']! as int,
        email: j['email']! as String,
        name: (j['name'] as String?) ?? '',
        isAdmin: (j['isAdmin'] as bool?) ?? false,
      );

  Map<String, Object?> toJson() => {'id': id, 'email': email, 'name': name, 'isAdmin': isAdmin};
}

class RemoteException implements Exception {
  const RemoteException(this.status, this.message);
  final int status;
  final String message;
  bool get unauthorized => status == 401;
  @override
  String toString() => 'RemoteException($status, $message)';
}

/// The Athar server. Tests replace it.
abstract class RemoteApi {
  Future<(String token, Account account)> signInWithGoogle(String idToken);
  Future<(String token, Account account)> signInWithApple(String identityToken, String rawNonce, String name);
  Future<Account> me(String token);

  /// Deletes the account and everything synced to it.
  Future<void> deleteAccount(String token);

  /// Stores events; already stored ids are ignored. Returns how many were new.
  Future<int> uploadEvents(String token, List<Map<String, Object?>> events);

  /// The account's events after [cursor], oldest first, a page at a time.
  Future<({List<Map<String, Object?>> events, int cursor, bool more})> downloadEvents(String token, int cursor);

  /// The account's profile (awrad and settings), or a null doc if none yet.
  Future<({Map<String, Object?>? doc, int updatedAt})> profile(String token);

  /// Offers a profile; the server keeps the newer and returns what it kept.
  Future<({Map<String, Object?>? doc, int updatedAt})> putProfile(String token, Map<String, Object?> doc, int updatedAt);

  /// Null when the content has not changed since [etag].
  Future<(AdhkarContent, String etag)?> adhkar({String? etag});

  Future<void> putCollection(String token, AdhkarCollection c);
  Future<void> putDhikr(String token, Dhikr d);
  Future<void> deleteDhikr(String token, String id);
  Future<void> reorder(String token, String collection, List<String> ids);

  /// Reading circles the signed-in user is in.
  Future<List<ReadingCircle>> circles(String token);
  Future<ReadingCircle> createCircle(String token,
      {required String name, required String bookTitle, required String bookAuthor, required int totalPages, required String displayName});

  /// Throws a 404 [RemoteException] when no circle has [code].
  Future<ReadingCircle> joinCircle(String token, String code, String displayName);
  Future<ReadingCircle> setCircleProgress(String token, int circleId, int pagesRead);

  /// Leaves, or as its leader removes [userId]; `null` is the user themself.
  Future<void> removeCircleMember(String token, int circleId, {int? userId});
  Future<void> deleteCircle(String token, int circleId);
}

class HttpRemoteApi implements RemoteApi {
  HttpRemoteApi(String baseUrl, {http.Client? client})
      : _base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
        _http = client ?? http.Client();

  final Uri _base;
  final http.Client _http;
  static const _timeout = Duration(seconds: 20);

  Uri _u(String path) => _base.resolve(path);

  Map<String, String> _headers(String? token) => {
        'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
      };

  Future<Map<String, Object?>> _send(String method, String path, {String? token, Object? body}) async {
    final req = http.Request(method, _u(path))..headers.addAll(_headers(token));
    if (body != null) req.body = jsonEncode(body);
    final res = await http.Response.fromStream(await _http.send(req).timeout(_timeout));
    final text = utf8.decode(res.bodyBytes);
    final json = text.isEmpty ? const <String, Object?>{} : jsonDecode(text) as Map<String, Object?>;
    if (res.statusCode >= 400) throw RemoteException(res.statusCode, (json['error'] as String?) ?? 'error');
    return json;
  }

  @override
  Future<(String, Account)> signInWithGoogle(String idToken) async {
    final j = await _send('POST', 'v1/auth/google', body: {'idToken': idToken});
    return (j['token']! as String, Account.fromJson((j['user']! as Map).cast()));
  }

  @override
  Future<(String, Account)> signInWithApple(String identityToken, String rawNonce, String name) async {
    final j = await _send('POST', 'v1/auth/apple',
        body: {'identityToken': identityToken, 'nonce': rawNonce, if (name.isNotEmpty) 'name': name});
    return (j['token']! as String, Account.fromJson((j['user']! as Map).cast()));
  }

  @override
  Future<void> deleteAccount(String token) => _send('DELETE', 'v1/me', token: token);

  @override
  Future<int> uploadEvents(String token, List<Map<String, Object?>> events) async =>
      (await _send('POST', 'v1/sync/events', token: token, body: {'events': events}))['added']! as int;

  @override
  Future<({List<Map<String, Object?>> events, int cursor, bool more})> downloadEvents(String token, int cursor) async {
    final j = await _send('GET', 'v1/sync/events?after=$cursor', token: token);
    return (
      events: [for (final e in j['events']! as List) (e as Map).cast<String, Object?>()],
      cursor: j['cursor']! as int,
      more: j['more']! as bool,
    );
  }

  static ({Map<String, Object?>? doc, int updatedAt}) _profile(Map<String, Object?> j) =>
      (doc: (j['doc'] as Map?)?.cast<String, Object?>(), updatedAt: (j['updatedAt'] as int?) ?? 0);

  @override
  Future<({Map<String, Object?>? doc, int updatedAt})> profile(String token) async =>
      _profile(await _send('GET', 'v1/sync/profile', token: token));

  @override
  Future<({Map<String, Object?>? doc, int updatedAt})> putProfile(
          String token, Map<String, Object?> doc, int updatedAt) async =>
      _profile(await _send('PUT', 'v1/sync/profile', token: token, body: {'doc': doc, 'updatedAt': updatedAt}));

  @override
  Future<Account> me(String token) async => Account.fromJson(await _send('GET', 'v1/me', token: token));

  @override
  Future<(AdhkarContent, String)?> adhkar({String? etag}) async {
    final res = await _http
        .get(_u('v1/adhkar'), headers: {'if-none-match': ?etag})
        .timeout(_timeout);
    if (res.statusCode == 304) return null;
    if (res.statusCode != 200) throw RemoteException(res.statusCode, 'content unavailable');
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, Object?>;
    return (AdhkarContent.fromJson(json), res.headers['etag'] ?? '');
  }

  @override
  Future<void> putCollection(String token, AdhkarCollection c) =>
      _send('PUT', 'v1/admin/adhkar/collections/${c.id}', token: token, body: {'title': c.title, 'sort': c.sort});

  @override
  Future<void> putDhikr(String token, Dhikr d) => _send('PUT', 'v1/admin/adhkar/items/${d.id}', token: token, body: {
        'collection': d.collection,
        'text': d.text,
        'repeat': d.repeat,
        'source': d.source,
        'note': d.note,
        'sort': d.sort,
      });

  @override
  Future<void> deleteDhikr(String token, String id) => _send('DELETE', 'v1/admin/adhkar/items/$id', token: token);

  @override
  Future<void> reorder(String token, String collection, List<String> ids) =>
      _send('POST', 'v1/admin/adhkar/collections/$collection/order', token: token, body: {'ids': ids});

  @override
  Future<List<ReadingCircle>> circles(String token) async => [
        for (final c in (await _send('GET', 'v1/circles', token: token))['circles']! as List)
          ReadingCircle.fromJson((c as Map).cast()),
      ];

  @override
  Future<ReadingCircle> createCircle(String token,
          {required String name,
          required String bookTitle,
          required String bookAuthor,
          required int totalPages,
          required String displayName}) async =>
      ReadingCircle.fromJson(await _send('POST', 'v1/circles', token: token, body: {
        'name': name,
        'bookTitle': bookTitle,
        'bookAuthor': bookAuthor,
        'totalPages': totalPages,
        'displayName': displayName,
      }));

  @override
  Future<ReadingCircle> joinCircle(String token, String code, String displayName) async => ReadingCircle.fromJson(
      await _send('POST', 'v1/circles/join', token: token, body: {'code': code, 'displayName': displayName}));

  @override
  Future<ReadingCircle> setCircleProgress(String token, int circleId, int pagesRead) async => ReadingCircle.fromJson(
      await _send('PUT', 'v1/circles/$circleId/progress', token: token, body: {'pagesRead': pagesRead}));

  @override
  Future<void> removeCircleMember(String token, int circleId, {int? userId}) =>
      _send('DELETE', 'v1/circles/$circleId/members/${userId ?? 'me'}', token: token);

  @override
  Future<void> deleteCircle(String token, int circleId) => _send('DELETE', 'v1/circles/$circleId', token: token);
}
