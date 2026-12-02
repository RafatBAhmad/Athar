import 'dart:math';

import 'package:postgres/postgres.dart';

import 'store.dart';

/// Reading circles: a leader creates one for a book and shares its code;
/// whoever joins with the code sees every member's name and progress.
class Circles {
  Circles(this.db);
  final Pool<void> db;

  static const maxMembers = 200;
  static const maxCirclesPerUser = 50;

  /// Letters and digits that cannot be confused when read aloud or typed.
  static const _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static final _random = Random.secure();
  static final codePattern = RegExp(r'^[A-Z2-9]{6}$');

  static String newCode() => List.generate(6, (_) => _alphabet[_random.nextInt(_alphabet.length)]).join();

  /// Normalises what a person typed: case, spaces and dashes do not matter.
  static String normaliseCode(Object? v) =>
      v is String ? v.toUpperCase().replaceAll(RegExp(r'[\s-]'), '') : '';

  Future<Map<String, Object?>> create(User u, Map<String, Object?> body) async {
    final name = _text(body['name'], 'name', max: 80);
    final bookTitle = _text(body['bookTitle'], 'bookTitle', max: 200);
    final bookAuthor = _text(body['bookAuthor'] ?? '', 'bookAuthor', max: 120, allowEmpty: true);
    final totalPages = _int(body['totalPages'], 'totalPages', min: 1, max: 100000);
    final displayName = _text(body['displayName'], 'displayName', max: 60);
    final id = await db.runTx((tx) async {
      await _checkCount(tx, u);
      for (var attempt = 0; attempt < 5; attempt++) {
        final rows = await tx.execute(
          Sql.named('INSERT INTO circles (code, name, book_title, book_author, total_pages, leader_id) '
              'VALUES (@code, @name, @title, @author, @pages, @u) ON CONFLICT (code) DO NOTHING RETURNING id'),
          parameters: {'code': newCode(), 'name': name, 'title': bookTitle, 'author': bookAuthor, 'pages': totalPages, 'u': u.id},
        );
        if (rows.isEmpty) continue;
        final id = rows.single[0]! as int;
        await tx.execute(
          Sql.named('INSERT INTO circle_members (circle_id, user_id, display_name) VALUES (@c, @u, @n)'),
          parameters: {'c': id, 'u': u.id, 'n': displayName},
        );
        return id;
      }
      throw StateError('could not find a free circle code');
    });
    return (await circle(u, id))!;
  }

  /// Joins the circle with [code], or updates the name shown if already in it.
  /// Returns null when there is no such circle.
  Future<Map<String, Object?>?> join(User u, Map<String, Object?> body) async {
    final code = normaliseCode(body['code']);
    if (!codePattern.hasMatch(code)) throw const InvalidInput('code must be 6 letters and digits');
    final displayName = _text(body['displayName'], 'displayName', max: 60);
    final id = await db.runTx((tx) async {
      final found = await tx.execute(Sql.named('SELECT id FROM circles WHERE code = @c'), parameters: {'c': code});
      if (found.isEmpty) return null;
      final id = found.single[0]! as int;
      final already = await tx.execute(
          Sql.named('SELECT 1 FROM circle_members WHERE circle_id = @c AND user_id = @u'), parameters: {'c': id, 'u': u.id});
      if (already.isEmpty) {
        await _checkCount(tx, u);
        final n = await tx.execute(Sql.named('SELECT count(*) FROM circle_members WHERE circle_id = @c'), parameters: {'c': id});
        if ((n.single[0]! as int) >= maxMembers) throw const InvalidInput('this circle is full');
      }
      await tx.execute(
        Sql.named('INSERT INTO circle_members (circle_id, user_id, display_name) VALUES (@c, @u, @n) '
            'ON CONFLICT (circle_id, user_id) DO UPDATE SET display_name = EXCLUDED.display_name'),
        parameters: {'c': id, 'u': u.id, 'n': displayName},
      );
      return id;
    });
    return id == null ? null : circle(u, id);
  }

  /// Every circle [u] is in, with its members.
  Future<List<Map<String, Object?>>> mine(User u) async {
    final rows = await db.execute(
      Sql.named('SELECT circle_id FROM circle_members WHERE user_id = @u ORDER BY joined_at'),
      parameters: {'u': u.id},
    );
    return [for (final r in rows) ?await circle(u, r[0]! as int)];
  }

  /// One circle as [u] sees it, or null if [u] is not a member.
  Future<Map<String, Object?>?> circle(User u, int id) async {
    final c = await db.execute(
      Sql.named('SELECT c.id, c.code, c.name, c.book_title, c.book_author, c.total_pages, c.leader_id '
          'FROM circles c JOIN circle_members m ON m.circle_id = c.id AND m.user_id = @u WHERE c.id = @id'),
      parameters: {'id': id, 'u': u.id},
    );
    if (c.isEmpty) return null;
    final row = c.single;
    final leader = row[6]! as int;
    final members = await db.execute(
      Sql.named('SELECT user_id, display_name, pages_read, updated_at FROM circle_members '
          'WHERE circle_id = @id ORDER BY pages_read DESC, joined_at'),
      parameters: {'id': id},
    );
    return {
      'id': row[0],
      'code': row[1],
      'name': row[2],
      'bookTitle': row[3],
      'bookAuthor': row[4],
      'totalPages': row[5],
      'isLeader': leader == u.id,
      'members': [
        for (final m in members)
          {
            'userId': m[0],
            'name': m[1],
            'pagesRead': m[2],
            'updatedAt': (m[3]! as DateTime).toUtc().toIso8601String(),
            'isLeader': m[0] == leader,
            'isMe': m[0] == u.id,
          },
      ],
    };
  }

  /// Sets how many pages [u] has read. Returns false if not a member.
  Future<bool> setProgress(User u, int id, Object? pagesRead) async {
    final pages = _int(pagesRead, 'pagesRead', min: 0, max: 100000);
    final r = await db.execute(
      Sql.named('UPDATE circle_members m SET pages_read = LEAST(@p, c.total_pages), updated_at = now() '
          'FROM circles c WHERE c.id = m.circle_id AND m.circle_id = @id AND m.user_id = @u'),
      parameters: {'p': pages, 'id': id, 'u': u.id},
    );
    return r.affectedRows > 0;
  }

  /// Removes [memberId] from the circle: anyone may leave; only the leader
  /// may remove someone else. The leader cannot leave, only end the circle.
  Future<bool> removeMember(User u, int id, int memberId) async {
    final c = await db.execute(Sql.named('SELECT leader_id FROM circles WHERE id = @id'), parameters: {'id': id});
    if (c.isEmpty) return false;
    final leader = c.single[0]! as int;
    if (memberId == leader) throw const InvalidInput('the leader ends the circle instead of leaving it');
    if (memberId != u.id && u.id != leader) return false;
    final r = await db.execute(
      Sql.named('DELETE FROM circle_members WHERE circle_id = @id AND user_id = @m'),
      parameters: {'id': id, 'm': memberId},
    );
    return r.affectedRows > 0;
  }

  /// Ends the circle for everyone. Only its leader may.
  Future<bool> delete(User u, int id) async {
    final r = await db.execute(
      Sql.named('DELETE FROM circles WHERE id = @id AND leader_id = @u'),
      parameters: {'id': id, 'u': u.id},
    );
    return r.affectedRows > 0;
  }

  /// The book a code leads to, for the public invitation page.
  Future<({String name, String bookTitle})?> preview(String code) async {
    final c = normaliseCode(code);
    if (!codePattern.hasMatch(c)) return null;
    final r = await db.execute(Sql.named('SELECT name, book_title FROM circles WHERE code = @c'), parameters: {'c': c});
    return r.isEmpty ? null : (name: r.single[0]! as String, bookTitle: r.single[1]! as String);
  }

  Future<void> _checkCount(TxSession tx, User u) async {
    final n = await tx.execute(Sql.named('SELECT count(*) FROM circle_members WHERE user_id = @u'), parameters: {'u': u.id});
    if ((n.single[0]! as int) >= maxCirclesPerUser) throw const InvalidInput('too many circles');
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
