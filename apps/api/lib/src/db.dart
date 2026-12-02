import 'package:postgres/postgres.dart';

/// Schema changes, applied in order exactly once. Never edit one that has
/// shipped; add a new one.
const migrations = <String>[
  // 1: accounts and adhkar content.
  '''
  CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    google_sub TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL,
    name TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_seen_at TIMESTAMPTZ NOT NULL DEFAULT now()
  );
  CREATE TABLE adhkar_collections (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    sort INT NOT NULL DEFAULT 0
  );
  CREATE TABLE adhkar_items (
    id TEXT PRIMARY KEY,
    collection_id TEXT NOT NULL REFERENCES adhkar_collections(id),
    sort INT NOT NULL DEFAULT 0,
    body TEXT NOT NULL,
    repeat INT NOT NULL DEFAULT 1 CHECK (repeat BETWEEN 1 AND 1000),
    source TEXT NOT NULL,
    note TEXT NOT NULL DEFAULT '',
    deleted BOOLEAN NOT NULL DEFAULT false,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_by BIGINT REFERENCES users(id)
  );
  CREATE INDEX adhkar_items_collection ON adhkar_items(collection_id, sort);
  -- Bumped on every content change, so apps fetch only when something changed.
  CREATE TABLE content_version (
    id INT PRIMARY KEY CHECK (id = 1),
    version BIGINT NOT NULL
  );
  INSERT INTO content_version VALUES (1, 1);
  -- Who changed what, kept forever.
  CREATE TABLE content_audit (
    id BIGSERIAL PRIMARY KEY,
    at TIMESTAMPTZ NOT NULL DEFAULT now(),
    user_id BIGINT NOT NULL REFERENCES users(id),
    action TEXT NOT NULL,
    entity TEXT NOT NULL,
    entity_id TEXT NOT NULL,
    after JSONB
  );
  INSERT INTO adhkar_collections (id, title, sort) VALUES
    ('sabah', 'أذكار الصباح', 1),
    ('masa', 'أذكار المساء', 2),
    ('prayer', 'أذكار بعد الصلاة', 3),
    ('sleep', 'أذكار النوم', 4);
  ''',
  // 2: Sign in with Apple. An account may have Google, Apple or both.
  '''
  ALTER TABLE users ALTER COLUMN google_sub DROP NOT NULL;
  ALTER TABLE users ADD COLUMN apple_sub TEXT UNIQUE;
  CREATE INDEX users_email ON users (lower(email));
  ''',
];

/// A pool of connections that replaces broken ones, so a database restart
/// on Railway does not leave the server failing every query.
Pool<void> openDatabase(String url) {
  final uri = Uri.parse(url);
  final userInfo = uri.userInfo.split(':');
  final local = uri.host.endsWith('.railway.internal') || uri.host == 'localhost' || uri.host == '127.0.0.1';
  return Pool.withEndpoints(
    [
      Endpoint(
        host: uri.host,
        port: uri.hasPort ? uri.port : 5432,
        database: uri.pathSegments.isEmpty ? 'postgres' : uri.pathSegments.first,
        username: Uri.decodeComponent(userInfo.first),
        password: userInfo.length > 1 ? Uri.decodeComponent(userInfo[1]) : null,
      ),
    ],
    settings: PoolSettings(
      maxConnectionCount: 5,
      maxConnectionAge: const Duration(minutes: 30),
      // Railway's internal network is private; public URLs need TLS.
      sslMode: uri.queryParameters['sslmode'] == 'require' || !local ? SslMode.require : SslMode.disable,
    ),
  );
}

/// Applies the migrations this database has not seen yet.
Future<void> migrate(Pool<void> db) async {
  await db.execute('CREATE TABLE IF NOT EXISTS schema_migrations (version INT PRIMARY KEY, at TIMESTAMPTZ NOT NULL DEFAULT now())');
  final done = {for (final r in await db.execute('SELECT version FROM schema_migrations')) r[0]! as int};
  for (var i = 0; i < migrations.length; i++) {
    final version = i + 1;
    if (done.contains(version)) continue;
    await db.runTx((tx) async {
      for (final statement in _split(migrations[i])) {
        await tx.execute(statement);
      }
      await tx.execute(Sql.named('INSERT INTO schema_migrations (version) VALUES (@v)'), parameters: {'v': version});
    });
  }
}

/// Splits a migration into statements. Migrations here contain no
/// semicolons inside strings or bodies.
List<String> _split(String sql) => [
      for (final s in sql.split(';'))
        if (s.replaceAll(RegExp(r'--[^\n]*'), '').trim().isNotEmpty) s.trim()
    ];
