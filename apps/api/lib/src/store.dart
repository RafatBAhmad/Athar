import 'package:postgres/postgres.dart';

import 'identity.dart';

class User {
  const User({required this.id, required this.email, required this.name});
  final int id;
  final String email;
  final String name;
}

/// A validation failure, reported to the client as 400.
class InvalidInput implements Exception {
  const InvalidInput(this.message);
  final String message;
}

/// Database access for accounts and adhkar content.
class Store {
  Store(this.db);
  final Pool<void> db;

  /// The account for [who], creating it on first sign-in. A verified email
  /// already used with the other provider joins that account, so the same
  /// person on an iPhone and an Android phone sees the same progress.
  Future<User> signIn(Identity who) => db.runTx((tx) async {
        final column = who.provider == 'apple' ? 'apple_sub' : 'google_sub';
        final params = {'sub': who.sub, 'email': who.email, 'name': who.name};
        // The name is kept when a provider sends none (Apple sends it once).
        const keepName = "name = CASE WHEN @name = '' THEN users.name ELSE @name END";

        var r = await tx.execute(
          Sql.named('UPDATE users SET email = CASE WHEN @email = \'\' THEN email ELSE @email END, $keepName, '
              'last_seen_at = now() WHERE $column = @sub RETURNING id, email, name'),
          parameters: params,
        );
        if (r.isEmpty && who.linkable) {
          r = await tx.execute(
            Sql.named('UPDATE users SET $column = @sub, $keepName, last_seen_at = now() '
                'WHERE id = (SELECT id FROM users WHERE lower(email) = @email AND $column IS NULL ORDER BY id LIMIT 1) '
                'RETURNING id, email, name'),
            parameters: params,
          );
        }
        if (r.isEmpty) {
          r = await tx.execute(
            Sql.named('INSERT INTO users ($column, email, name) VALUES (@sub, @email, @name) RETURNING id, email, name'),
            parameters: params,
          );
        }
        return _user(r.single);
      });

  Future<User?> userById(int id) async {
    final r = await db.execute(Sql.named('SELECT id, email, name FROM users WHERE id = @id'), parameters: {'id': id});
    return r.isEmpty ? null : _user(r.single);
  }

  static User _user(ResultRow r) => User(id: r[0]! as int, email: r[1]! as String, name: r[2]! as String);

  Future<int> contentVersion() async =>
      (await db.execute('SELECT version FROM content_version WHERE id = 1')).single[0]! as int;

  /// Every collection and every live item, in display order.
  Future<Map<String, Object?>> adhkar() async {
    final version = await contentVersion();
    final collections = await db.execute('SELECT id, title, sort FROM adhkar_collections ORDER BY sort, id');
    final items = await db.execute(
        'SELECT id, collection_id, sort, body, repeat, source, note FROM adhkar_items WHERE NOT deleted ORDER BY collection_id, sort, id');
    return {
      'version': version,
      'collections': [
        for (final c in collections) {'id': c[0], 'title': c[1], 'sort': c[2]}
      ],
      'items': [
        for (final i in items)
          {'id': i[0], 'collection': i[1], 'sort': i[2], 'text': i[3], 'repeat': i[4], 'source': i[5], 'note': i[6]}
      ],
    };
  }

  static final _id = RegExp(r'^[a-z0-9][a-z0-9-]{0,63}$');

  /// Adds or edits a collection.
  Future<void> putCollection(User by, String id, Map<String, Object?> body) async {
    if (!_id.hasMatch(id)) throw const InvalidInput('bad id');
    final title = _text(body['title'], 'title', max: 100);
    final sort = _int(body['sort'] ?? 0, 'sort', min: -100000, max: 100000);
    await db.runTx((tx) async {
      await tx.execute(
        Sql.named('''INSERT INTO adhkar_collections (id, title, sort) VALUES (@id, @title, @sort)
                     ON CONFLICT (id) DO UPDATE SET title = @title, sort = @sort'''),
        parameters: {'id': id, 'title': title, 'sort': sort},
      );
      await _changed(tx, by, 'put', 'collection', id, {'title': title, 'sort': sort});
    });
  }

  /// Adds or edits one dhikr. Every dhikr must cite where it comes from.
  Future<void> putItem(User by, String id, Map<String, Object?> body) async {
    if (!_id.hasMatch(id)) throw const InvalidInput('bad id');
    final item = {
      'collection': _text(body['collection'], 'collection', max: 64),
      'sort': _int(body['sort'] ?? 0, 'sort', min: -100000, max: 100000),
      'text': _text(body['text'], 'text', max: 5000),
      'repeat': _int(body['repeat'] ?? 1, 'repeat', min: 1, max: 1000),
      'source': _text(body['source'], 'source', max: 500),
      'note': body['note'] == null ? '' : _text(body['note'], 'note', max: 2000, allowEmpty: true),
    };
    await db.runTx((tx) async {
      final exists = await tx.execute(Sql.named('SELECT 1 FROM adhkar_collections WHERE id = @c'),
          parameters: {'c': item['collection']});
      if (exists.isEmpty) throw const InvalidInput('unknown collection');
      await tx.execute(
        Sql.named('''
          INSERT INTO adhkar_items (id, collection_id, sort, body, repeat, source, note, updated_by)
          VALUES (@id, @collection, @sort, @text, @repeat, @source, @note, @by)
          ON CONFLICT (id) DO UPDATE SET collection_id = @collection, sort = @sort, body = @text,
            repeat = @repeat, source = @source, note = @note, deleted = false,
            updated_at = now(), updated_by = @by'''),
        parameters: {...item, 'id': id, 'by': by.id},
      );
      await _changed(tx, by, 'put', 'item', id, item);
    });
  }

  /// Hides a dhikr from the apps. The row and its history stay.
  Future<bool> deleteItem(User by, String id) => db.runTx((tx) async {
        final r = await tx.execute(
          Sql.named('UPDATE adhkar_items SET deleted = true, updated_at = now(), updated_by = @by WHERE id = @id AND NOT deleted'),
          parameters: {'id': id, 'by': by.id},
        );
        if (r.affectedRows == 0) return false;
        await _changed(tx, by, 'delete', 'item', id, null);
        return true;
      });

  /// Puts a collection's items in the given order.
  Future<void> reorder(User by, String collection, List<Object?> ids) async {
    final list = [for (final i in ids) _text(i, 'ids', max: 64)];
    await db.runTx((tx) async {
      for (var i = 0; i < list.length; i++) {
        await tx.execute(
          Sql.named('UPDATE adhkar_items SET sort = @s WHERE id = @id AND collection_id = @c'),
          parameters: {'s': i, 'id': list[i], 'c': collection},
        );
      }
      await _changed(tx, by, 'reorder', 'collection', collection, {'ids': list});
    });
  }

  Future<void> _changed(TxSession tx, User by, String action, String entity, String id, Map<String, Object?>? after) async {
    await tx.execute('UPDATE content_version SET version = version + 1 WHERE id = 1');
    await tx.execute(
      Sql.named('INSERT INTO content_audit (user_id, action, entity, entity_id, after) VALUES (@u, @a, @e, @i, @after)'),
      parameters: {'u': by.id, 'a': action, 'e': entity, 'i': id, 'after': after == null ? null : TypedValue(Type.jsonb, after)},
    );
  }

  static String _text(Object? v, String field, {required int max, bool allowEmpty = false}) {
    if (v is! String) throw InvalidInput('$field must be text');
    final t = v.trim();
    if (!allowEmpty && t.isEmpty) throw InvalidInput('$field is required');
    if (t.length > max) throw InvalidInput('$field is too long');
    return t;
  }

  static int _int(Object? v, String field, {required int min, required int max}) {
    if (v is! int || v < min || v > max) throw InvalidInput('$field must be a whole number from $min to $max');
    return v;
  }
}
