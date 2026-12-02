import 'dart:convert';
import 'dart:io';

import 'package:athar_api/athar_api.dart';
import 'package:crypto/crypto.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

/// A stand-in for Google: an RSA key we sign test ID tokens with.
late RSAPrivateKey googlePrivate;
late JWTKey googlePublic;
const clientId = 'web-client.apps.googleusercontent.com';
const bundleId = 'com.daad.athar';
const admin = 'rafat.b.ahmad@gmail.com';

String googleToken({
  String sub = '111',
  String email = admin,
  bool verified = true,
  String aud = clientId,
  String kid = 'test-key',
  Duration expiresIn = const Duration(hours: 1),
}) =>
    JWT(
      {'sub': sub, 'email': email, 'email_verified': verified, 'aud': aud, 'name': 'رأفت'},
      issuer: 'https://accounts.google.com',
      header: {'kid': kid},
    ).sign(googlePrivate, algorithm: JWTAlgorithm.RS256, expiresIn: expiresIn);

/// An Apple identity token. Apple puts the SHA-256 of the app's nonce in it.
String appleToken({
  String sub = 'apple-1',
  String email = admin,
  String nonce = 'raw-nonce',
  String aud = bundleId,
}) =>
    JWT(
      {
        'sub': sub,
        'email': email,
        'email_verified': 'true',
        'aud': aud,
        'nonce': sha256.convert(utf8.encode(nonce)).toString(),
      },
      issuer: 'https://appleid.apple.com',
      header: {'kid': 'apple-key'},
    ).sign(googlePrivate, algorithm: JWTAlgorithm.RS256, expiresIn: const Duration(minutes: 10));

void main() {
  late Pool<void> db;
  late Handler api;

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('athar-api-test');
    final key = '${dir.path}/key.pem';
    await Process.run('openssl', ['genrsa', '-traditional', '-out', key, '2048']);
    await Process.run('openssl', ['rsa', '-in', key, '-pubout', '-out', '$key.pub']);
    googlePrivate = RSAPrivateKey(File(key).readAsStringSync());
    googlePublic = RSAPublicKey(File('$key.pub').readAsStringSync());
  });

  setUp(() async {
    db = openDatabase(Platform.environment['TEST_DATABASE_URL'] ??
        'postgres://athar@localhost:55432/athar_test');
    await db.execute('DROP SCHEMA public CASCADE');
    await db.execute('CREATE SCHEMA public');
    await migrate(db);
    api = Api(
      store: Store(db),
      google: TokenVerifier.google(clientIds: {clientId}, keys: () async => {'test-key': googlePublic}),
      apple: TokenVerifier.apple(clientIds: {bundleId}, keys: () async => {'apple-key': googlePublic}),
      sessions: Sessions('a' * 40),
      adminEmails: {admin},
      contactEmail: 'support@example.com',
    ).handler;
  });

  tearDown(() => db.close());

  Future<Response> call(String method, String path, {Object? body, String? token, Map<String, String>? headers}) =>
      Future.value(api(Request(method, Uri.parse('http://api$path'),
          body: body == null ? null : jsonEncode(body),
          headers: {if (token != null) 'authorization': 'Bearer $token', ...?headers})));

  Future<Map<String, dynamic>> json(Response r) async => jsonDecode(await r.readAsString()) as Map<String, dynamic>;

  Future<String> signIn({String email = admin, String sub = '111'}) async {
    final r = await call('POST', '/v1/auth/google', body: {'idToken': googleToken(email: email, sub: sub)});
    expect(r.statusCode, 200);
    return (await json(r))['token'] as String;
  }

  const dhikr = {'collection': 'sabah', 'text': 'نص الذكر', 'repeat': 3, 'source': 'المصدر، ص 1'};

  test('migrations apply once and seed the four collections', () async {
    await migrate(db); // a second run changes nothing
    final r = await json(await call('GET', '/v1/adhkar'));
    expect((r['collections'] as List).map((c) => c['id']), ['sabah', 'masa', 'prayer', 'sleep']);
    expect(r['items'], isEmpty);
  });

  test('Google sign-in creates the account; the admin email is an admin', () async {
    final r = await call('POST', '/v1/auth/google', body: {'idToken': googleToken()});
    final body = await json(r);
    expect(body['user']['email'], admin);
    expect(body['user']['isAdmin'], isTrue);
    final me = await json(await call('GET', '/v1/me', token: body['token'] as String));
    expect(me['isAdmin'], isTrue);

    final other = await call('POST', '/v1/auth/google', body: {'idToken': googleToken(email: 'someone@gmail.com', sub: '222')});
    expect((await json(other))['user']['isAdmin'], isFalse);
  });

  test('Sign in with Apple checks the nonce and keeps the name shared once', () async {
    Future<Response> apple(String token, {String nonce = 'raw-nonce', String? name}) => call('POST', '/v1/auth/apple',
        body: {'identityToken': token, 'nonce': nonce, 'name': ?name});

    final first = await json(await apple(appleToken(email: 'x@privaterelay.appleid.com'), name: 'رأفت'));
    expect(first['user']['name'], 'رأفت');
    // Apple sends the name only the first time; it is kept.
    final again = await json(await apple(appleToken(email: 'x@privaterelay.appleid.com')));
    expect(again['user']['id'], first['user']['id']);
    expect(again['user']['name'], 'رأفت');

    expect((await apple(appleToken(), nonce: 'replayed')).statusCode, 401);
    expect((await apple(appleToken(aud: 'another.app'))).statusCode, 401);
    expect((await call('POST', '/v1/auth/apple', body: {'identityToken': appleToken()})).statusCode, 401);
  });

  test('the same verified email on Google and Apple is one account', () async {
    final google = await json(await call('POST', '/v1/auth/google', body: {'idToken': googleToken()}));
    final apple = await json(await call('POST', '/v1/auth/apple',
        body: {'identityToken': appleToken(sub: 'apple-2'), 'nonce': 'raw-nonce'}));
    expect(apple['user']['id'], google['user']['id']);
    expect(apple['user']['isAdmin'], isTrue);

    // A private relay address cannot be matched, so it stays a separate account.
    final hidden = await json(await call('POST', '/v1/auth/apple',
        body: {'identityToken': appleToken(sub: 'apple-3', email: 'y@privaterelay.appleid.com'), 'nonce': 'raw-nonce'}));
    expect(hidden['user']['id'], isNot(google['user']['id']));
  });

  test('tokens Google did not issue for us are refused', () async {
    Future<int> status(String t) async => (await call('POST', '/v1/auth/google', body: {'idToken': t})).statusCode;
    expect(await status(googleToken(aud: 'someone-elses-app')), 401);
    expect(await status(googleToken(verified: false)), 401);
    expect(await status(googleToken(kid: 'unknown')), 401);
    expect(await status(googleToken(expiresIn: const Duration(seconds: -10))), 401);
    expect(await status('not.a.token'), 401);
    // Signed with a shared secret instead of Google's key.
    final forged = JWT({'sub': '1', 'email': admin, 'email_verified': true, 'aud': clientId},
            issuer: 'https://accounts.google.com', header: {'kid': 'test-key'})
        .sign(SecretKey('guess'), algorithm: JWTAlgorithm.HS256);
    expect(await status(forged), 401);
  });

  test('only the admin can edit content; edits bump the version and are audited', () async {
    final token = await signIn();
    final user = await signIn(email: 'someone@gmail.com', sub: '222');

    expect((await call('PUT', '/v1/admin/adhkar/items/d1', body: dhikr)).statusCode, 401);
    expect((await call('PUT', '/v1/admin/adhkar/items/d1', body: dhikr, token: user)).statusCode, 403);

    final before = (await json(await call('GET', '/v1/adhkar')))['version'] as int;
    final put = await call('PUT', '/v1/admin/adhkar/items/d1', body: dhikr, token: token);
    expect(put.statusCode, 200);
    final after = await json(await call('GET', '/v1/adhkar'));
    expect(after['version'], before + 1);
    expect(after['items'], [
      {'id': 'd1', 'collection': 'sabah', 'sort': 0, 'text': 'نص الذكر', 'repeat': 3, 'source': 'المصدر، ص 1', 'note': ''}
    ]);
    final audit = await db.execute('SELECT action, entity, entity_id FROM content_audit');
    expect(audit.single.toList(), ['put', 'item', 'd1']);
  });

  test('every dhikr needs its source, a real collection and a sane count', () async {
    final token = await signIn();
    Future<int> put(Map<String, Object?> body) async =>
        (await call('PUT', '/v1/admin/adhkar/items/d1', body: body, token: token)).statusCode;
    expect(await put({...dhikr, 'source': '  '}), 400);
    expect(await put({...dhikr}..remove('source')), 400);
    expect(await put({...dhikr, 'collection': 'nowhere'}), 400);
    expect(await put({...dhikr, 'repeat': 0}), 400);
    expect(await put({...dhikr, 'text': ''}), 400);
    expect((await call('PUT', '/v1/admin/adhkar/items/BAD ID', body: dhikr, token: token)).statusCode, 400);
  });

  test('deleting hides a dhikr; reordering changes the order', () async {
    final token = await signIn();
    for (final id in ['a', 'b', 'c']) {
      await call('PUT', '/v1/admin/adhkar/items/$id', body: {...dhikr, 'text': id}, token: token);
    }
    await call('POST', '/v1/admin/adhkar/collections/sabah/order', body: {'ids': ['c', 'a', 'b']}, token: token);
    expect((await call('DELETE', '/v1/admin/adhkar/items/a', token: token)).statusCode, 200);
    expect((await call('DELETE', '/v1/admin/adhkar/items/a', token: token)).statusCode, 404);
    final items = (await json(await call('GET', '/v1/adhkar')))['items'] as List;
    expect(items.map((i) => i['id']), ['c', 'b']);
  });

  test('admins can add a collection', () async {
    final token = await signIn();
    final r = await call('PUT', '/v1/admin/adhkar/collections/travel', body: {'title': 'أذكار السفر', 'sort': 5}, token: token);
    expect(r.statusCode, 200);
    final cs = (await json(await call('GET', '/v1/adhkar')))['collections'] as List;
    expect(cs.last, {'id': 'travel', 'title': 'أذكار السفر', 'sort': 5});
  });

  test('apps that already have the latest content get 304', () async {
    final first = await call('GET', '/v1/adhkar');
    final etag = first.headers['etag']!;
    expect((await call('GET', '/v1/adhkar', headers: {'if-none-match': etag})).statusCode, 304);
    await call('PUT', '/v1/admin/adhkar/items/x', body: dhikr, token: await signIn());
    expect((await call('GET', '/v1/adhkar', headers: {'if-none-match': etag})).statusCode, 200);
  });

  Map<String, Object?> event(String id, {String type = 'wird.completed'}) => {
        'id': id,
        'type': type,
        'v': 1,
        'payload': {'wirdId': 'duha'},
        'occurredAt': 1,
        'recordedAt': 1,
        'localDate': '2026-12-02',
        'deviceId': 'phone-a',
      };

  test('events sync between phones: union by id, paged by cursor', () async {
    final token = await signIn();
    final up = await call('POST', '/v1/sync/events', body: {'events': [event('e1'), event('e2')]}, token: token);
    expect((await json(up))['added'], 2);
    // Retrying the same upload adds nothing.
    final again = await call('POST', '/v1/sync/events', body: {'events': [event('e2'), event('e3')]}, token: token);
    expect((await json(again))['added'], 1);

    final page = await json(await call('GET', '/v1/sync/events?after=0', token: token));
    expect((page['events'] as List).map((e) => e['id']), ['e1', 'e2', 'e3']);
    expect(page['events'][0], event('e1')); // stored exactly as sent
    expect(page['more'], isFalse);
    final rest = await json(await call('GET', '/v1/sync/events?after=${page['cursor']}', token: token));
    expect(rest['events'], isEmpty);
    expect(rest['cursor'], page['cursor']);
  });

  test('each account sees only its own events', () async {
    final a = await signIn();
    final b = await signIn(email: 'someone@gmail.com', sub: '222');
    await call('POST', '/v1/sync/events', body: {'events': [event('mine')]}, token: a);
    final theirs = await json(await call('GET', '/v1/sync/events?after=0', token: b));
    expect(theirs['events'], isEmpty);
    expect((await call('GET', '/v1/sync/events?after=0')).statusCode, 401);
  });

  test('uploads are checked before anything is stored', () async {
    final token = await signIn();
    Future<int> up(List<Object?> events) async =>
        (await call('POST', '/v1/sync/events', body: {'events': events}, token: token)).statusCode;
    expect(await up([{'id': 'no type', 'occurredAt': 1, 'recordedAt': 1, 'localDate': 'x'}]), 400);
    expect(await up([event('ok'), {...event('bad id!')}]), 400);
    expect(await up([for (var i = 0; i < 501; i++) event('e$i')]), 400);
    expect(await up([{...event('big'), 'payload': {'text': 'x' * 20000}}]), 400);
    final page = await json(await call('GET', '/v1/sync/events?after=0', token: token));
    expect(page['events'], isEmpty); // the valid one in a bad batch was not kept either
  });

  test('the profile keeps the newest copy', () async {
    final token = await signIn();
    expect((await json(await call('GET', '/v1/sync/profile', token: token)))['doc'], isNull);
    final first = await json(await call('PUT', '/v1/sync/profile', body: {'doc': {'v': 1}, 'updatedAt': 100}, token: token));
    expect(first['doc'], {'v': 1});
    // An older copy from another phone does not overwrite it, and learns the newer one.
    final stale = await json(await call('PUT', '/v1/sync/profile', body: {'doc': {'v': 0}, 'updatedAt': 50}, token: token));
    expect(stale, {'doc': {'v': 1}, 'updatedAt': 100});
    final newer = await json(await call('PUT', '/v1/sync/profile', body: {'doc': {'v': 2}, 'updatedAt': 200}, token: token));
    expect(newer['doc'], {'v': 2});
  });

  test('deleting the account removes it and its synced data', () async {
    final token = await signIn();
    await call('PUT', '/v1/admin/adhkar/items/d1', body: dhikr, token: token); // leaves an audit row
    await call('POST', '/v1/sync/events', body: {'events': [event('e1')]}, token: token);
    await call('PUT', '/v1/sync/profile', body: {'doc': {'v': 1}, 'updatedAt': 1}, token: token);
    expect((await call('DELETE', '/v1/me', token: token)).statusCode, 200);
    expect((await call('GET', '/v1/me', token: token)).statusCode, 401);
    expect((await db.execute('SELECT count(*) FROM user_events')).single[0], 0);
    expect((await db.execute('SELECT count(*) FROM user_profile')).single[0], 0);
    expect((await db.execute('SELECT user_id FROM content_audit')).single[0], isNull);
    // Signing in again starts a fresh account.
    final fresh = await json(await call('POST', '/v1/auth/google', body: {'idToken': googleToken()}));
    final page = await json(await call('GET', '/v1/sync/events?after=0', token: fresh['token'] as String));
    expect(page['events'], isEmpty);
  });

  test('content files fill an empty collection once, and never over edits', () async {
    final doc = {
      'collection': 'masa',
      'title': 'أذكار المساء',
      'items': [
        {'id': 'masa-01', 'text': 'أ', 'repeat': 1, 'note': '', 'source': 'م'},
        {'id': 'masa-02', 'text': 'ب', 'repeat': 3, 'note': 'ن', 'source': 'م'},
      ],
    };
    expect(await seedCollection(db, doc), 2);
    expect(await seedCollection(db, doc), 0); // already there
    final content = await json(await call('GET', '/v1/adhkar'));
    expect((content['items'] as List).map((i) => i['id']), ['masa-01', 'masa-02']);
    expect((await db.execute("SELECT action, user_id FROM content_audit")).single.toList(), ['seed', null]);

    // After the admin deletes everything, it stays deleted.
    final token = await signIn();
    for (final id in ['masa-01', 'masa-02']) {
      await call('DELETE', '/v1/admin/adhkar/items/$id', token: token);
    }
    expect(await seedCollection(db, doc), 0);
    expect((await json(await call('GET', '/v1/adhkar')))['items'], isEmpty);
  });

  test('a content file can bring a new collection, placed by its sort', () async {
    final doc = {
      'collection': 'wake',
      'title': 'أذكار الاستيقاظ من النوم',
      'sort': 5,
      'items': [
        {'id': 'wake-01', 'text': 'أ', 'repeat': 1, 'note': '', 'source': 'م'},
      ],
    };
    expect(await seedCollection(db, doc), 1);
    final cs = (await json(await call('GET', '/v1/adhkar')))['collections'] as List;
    expect(cs.last, {'id': 'wake', 'title': 'أذكار الاستيقاظ من النوم', 'sort': 5});
  });

  group('reading circles', () {
    Future<Map<String, dynamic>> create(String token) async {
      final r = await call('POST', '/v1/circles',
          body: {'name': 'حلقة الفجر', 'bookTitle': 'رياض الصالحين', 'totalPages': 400, 'displayName': 'أبو عمر'},
          token: token);
      expect(r.statusCode, 200);
      return json(r);
    }

    test('a leader shares a code; members see each other and their progress', () async {
      final leader = await signIn();
      final c = await create(leader);
      expect(c['code'], matches(RegExp(r'^[A-Z2-9]{6}$')));
      expect(c['isLeader'], isTrue);
      expect((c['members'] as List).single['name'], 'أبو عمر');

      final member = await signIn(email: 'someone@gmail.com', sub: '222');
      // Codes are forgiving: case and spaces do not matter.
      final code = (c['code'] as String).toLowerCase();
      final joined = await json(await call('POST', '/v1/circles/join',
          body: {'code': '${code.substring(0, 3)} ${code.substring(3)}', 'displayName': 'سارة'}, token: member));
      expect(joined['isLeader'], isFalse);
      expect((joined['members'] as List).map((m) => m['name']), containsAll(['أبو عمر', 'سارة']));

      final id = c['id'];
      final after = await json(await call('PUT', '/v1/circles/$id/progress', body: {'pagesRead': 120}, token: member));
      expect((after['members'] as List).first, containsPair('name', 'سارة'));
      expect((after['members'] as List).first['pagesRead'], 120);
      // Never past the end of the book.
      await call('PUT', '/v1/circles/$id/progress', body: {'pagesRead': 9999}, token: member);
      final seen = await json(await call('GET', '/v1/circles/$id', token: leader));
      expect((seen['members'] as List).firstWhere((m) => m['name'] == 'سارة')['pagesRead'], 400);
      // No email is ever in a circle.
      expect(jsonEncode(seen), isNot(contains('@')));

      final list = await json(await call('GET', '/v1/circles', token: member));
      expect((list['circles'] as List).single['bookTitle'], 'رياض الصالحين');
    });

    test('outsiders see nothing; a wrong code is not found', () async {
      final c = await create(await signIn());
      final outsider = await signIn(email: 'other@gmail.com', sub: '333');
      expect((await call('GET', '/v1/circles/${c['id']}', token: outsider)).statusCode, 404);
      expect((await call('PUT', '/v1/circles/${c['id']}/progress', body: {'pagesRead': 1}, token: outsider)).statusCode, 404);
      expect((await call('POST', '/v1/circles/join', body: {'code': 'ZZZZZZ', 'displayName': 'x'}, token: outsider)).statusCode, 404);
      expect((await call('POST', '/v1/circles/join', body: {'code': '12', 'displayName': 'x'}, token: outsider)).statusCode, 400);
      expect((await call('GET', '/v1/circles')).statusCode, 401);
    });

    test('members leave, the leader removes or ends, and deleting an account leaves', () async {
      final leader = await signIn();
      final c = await create(leader);
      final id = c['id'];
      final a = await signIn(email: 'a@gmail.com', sub: '444');
      final b = await signIn(email: 'b@gmail.com', sub: '555');
      for (final t in [a, b]) {
        await call('POST', '/v1/circles/join', body: {'code': c['code'], 'displayName': 'عضو'}, token: t);
      }
      // A member cannot remove another; the leader cannot leave.
      final bId = ((await json(await call('GET', '/v1/circles/$id', token: b)))['members'] as List)
          .firstWhere((m) => m['isMe'] == true)['userId'];
      expect((await call('DELETE', '/v1/circles/$id/members/$bId', token: a)).statusCode, 404);
      expect((await call('DELETE', '/v1/circles/$id/members/me', token: leader)).statusCode, 400);

      expect((await call('DELETE', '/v1/circles/$id/members/me', token: a)).statusCode, 200);
      expect((await call('DELETE', '/v1/circles/$id/members/$bId', token: leader)).statusCode, 200);
      expect(((await json(await call('GET', '/v1/circles/$id', token: leader)))['members'] as List), hasLength(1));

      // Only the leader ends it.
      expect((await call('DELETE', '/v1/circles/$id', token: a)).statusCode, 404);
      expect((await call('DELETE', '/v1/circles/$id', token: leader)).statusCode, 200);
      expect((await json(await call('GET', '/v1/circles', token: leader)))['circles'], isEmpty);

      // Deleting the leader's account ends their circles.
      final c2 = await create(leader);
      await call('POST', '/v1/circles/join', body: {'code': c2['code'], 'displayName': 'عضو'}, token: a);
      await call('DELETE', '/v1/me', token: leader);
      expect((await json(await call('GET', '/v1/circles', token: a)))['circles'], isEmpty);
    });

    test('the shared link shows the book and code, never the members', () async {
      final c = await create(await signIn());
      final page = await (await call('GET', '/c/${(c['code'] as String).toLowerCase()}')).readAsString();
      expect(page, contains('رياض الصالحين'));
      expect(page, contains(c['code'] as String));
      expect(page, isNot(contains('أبو عمر')));
      expect(await (await call('GET', '/c/ZZZZZZ')).readAsString(), contains('لم نجد هذه الحلقة'));
    });
  });

  test('the app-link files name the app and its signing key', () async {
    final android = jsonDecode(await (await call('GET', '/.well-known/assetlinks.json')).readAsString()) as List;
    final target = (android.single as Map)['target'] as Map;
    expect(target['package_name'], 'com.daad.athar');
    expect(target['sha256_cert_fingerprints'], contains(startsWith('09:3F:15')));
    final r = await call('GET', '/.well-known/apple-app-site-association');
    expect(r.headers['content-type'], startsWith('application/json'));
    final apple = jsonDecode(await r.readAsString()) as Map;
    expect(jsonEncode(apple), contains('8NUQAGMTWT.com.daad.athar'));
    expect(jsonEncode(apple), contains('/c/*'));
    // A Play signing key from the environment is added beside the upload key.
    final c = Config.fromEnvironment({
      'DATABASE_URL': 'postgres://x', 'SESSION_SECRET': 'x' * 40, 'GOOGLE_CLIENT_IDS': 'a',
      'ANDROID_CERT_SHA256': 'aa:bb',
    });
    expect(c.androidCertFingerprints, hasLength(2));
    expect(c.androidCertFingerprints, contains('AA:BB'));
  });

  test('the home page and privacy policy are public', () async {
    final home = await call('GET', '/');
    expect(home.statusCode, 200);
    expect(home.headers['content-type'], contains('text/html'));
    final privacy = await (await call('GET', '/privacy')).readAsString();
    expect(privacy, contains('سياسة الخصوصية'));
    expect(privacy, contains('Privacy policy'));
    expect(privacy, contains('mailto:support@example.com'));
  });

  test('the server recovers when the database drops its connections', () async {
    expect((await call('GET', '/v1/adhkar')).statusCode, 200);
    // What a database restart on Railway does to open connections.
    await Process.run('psql', [
      Platform.environment['TEST_DATABASE_URL'] ?? 'postgres://athar@localhost:55432/athar_test',
      '-c',
      "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = current_database() AND pid <> pg_backend_pid()",
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final statuses = [for (var i = 0; i < 3; i++) (await call('GET', '/v1/adhkar')).statusCode];
    expect(statuses.last, 200, reason: 'statuses: $statuses');
  });

  test('sessions from another secret or expired are refused', () async {
    final stranger = Sessions('b' * 40).issue(1);
    expect((await call('GET', '/v1/me', token: stranger)).statusCode, 401);
    final expired = Sessions('a' * 40, lifetime: const Duration(seconds: -1)).issue(1);
    expect((await call('GET', '/v1/me', token: expired)).statusCode, 401);
  });
}
