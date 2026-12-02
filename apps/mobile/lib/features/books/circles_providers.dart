import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/remote/remote_api.dart';
import '../../domain/books/books.dart';
import '../../domain/books/circles.dart';
import '../account/account_providers.dart';
import 'books_providers.dart';

/// Which book on this phone each circle follows.
class CircleLinksNotifier extends Notifier<Map<int, String>> {
  @override
  Map<int, String> build() => parseCircleLinks(ref.watch(settingsRepositoryProvider).circleLinks);

  Future<void> link(int circleId, String bookId) => _save({...state, circleId: bookId});

  Future<void> unlink(int circleId) => _save({...state}..remove(circleId));

  Future<void> _save(Map<int, String> links) async {
    state = links;
    await ref.read(settingsRepositoryProvider).setCircleLinks(encodeCircleLinks(links));
  }
}

final circleLinksProvider = NotifierProvider<CircleLinksNotifier, Map<int, String>>(CircleLinksNotifier.new);

/// The user's circles from the server; empty when signed out.
class CirclesNotifier extends AsyncNotifier<List<ReadingCircle>> {
  @override
  Future<List<ReadingCircle>> build() async {
    final api = ref.watch(remoteApiProvider);
    final session = ref.watch(sessionProvider).value;
    if (api == null || session == null) return const [];
    return api.circles(session.token);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(build);
  }

  /// Puts a circle the server just returned in place of its old copy.
  void put(ReadingCircle c) {
    final list = [...?state.value];
    final i = list.indexWhere((x) => x.id == c.id);
    i < 0 ? list.add(c) : list[i] = c;
    state = AsyncData(list);
  }

  void drop(int id) => state = AsyncData([for (final c in state.value ?? const <ReadingCircle>[]) if (c.id != id) c]);
}

final circlesProvider = AsyncNotifierProvider<CirclesNotifier, List<ReadingCircle>>(CirclesNotifier.new);

/// The name shown to other members, unless the user types another.
final circleDisplayNameProvider = Provider<String>((ref) {
  final own = ref.watch(settingsRepositoryProvider).userName;
  if (own != null && own.trim().isNotEmpty) return own.trim();
  return ref.watch(sessionProvider).value?.account.name ?? '';
});

/// Creating, joining and leaving circles, and reporting progress.
class CircleActions {
  CircleActions(this._ref);
  final Ref _ref;

  String get _token => _ref.read(sessionProvider).value!.token;
  RemoteApi get _api => _ref.read(remoteApiProvider)!;

  /// A circle for [book], led by the user, already showing their progress.
  Future<ReadingCircle> create(Book book, {required String name, required String displayName}) async {
    var c = await _api.createCircle(_token,
        name: name, bookTitle: book.title, bookAuthor: book.author, totalPages: book.totalPages, displayName: displayName);
    await _ref.read(circleLinksProvider.notifier).link(c.id, book.id);
    if (book.pagesRead > 0) c = await _api.setCircleProgress(_token, c.id, book.pagesRead);
    await _remember(c.id, book.pagesRead);
    _ref.read(circlesProvider.notifier).put(c);
    return c;
  }

  /// Joins with [code] and follows the circle's book on this phone: a
  /// current book with the same title and length, or a new one.
  Future<ReadingCircle> join(String code, {required String displayName}) async {
    var c = await _api.joinCircle(_token, normaliseCircleCode(code), displayName);
    final books = _ref.read(booksProvider).value ?? const <Book>[];
    final linked = _ref.read(circleLinksProvider);
    final match = books
        .where((b) => !b.archived && b.title == c.bookTitle && b.totalPages == c.totalPages && !linked.values.contains(b.id))
        .firstOrNull;
    final bookId = linked[c.id] ??
        match?.id ??
        await _ref.read(bookActionsProvider).add(title: c.bookTitle, author: c.bookAuthor, totalPages: c.totalPages);
    await _ref.read(circleLinksProvider.notifier).link(c.id, bookId);
    final read = match?.pagesRead ?? 0;
    if (read > 0) c = await _api.setCircleProgress(_token, c.id, read);
    await _remember(c.id, read);
    _ref.read(circlesProvider.notifier).put(c);
    return c;
  }

  Future<void> leave(ReadingCircle c) async {
    if (c.isLeader) {
      await _api.deleteCircle(_token, c.id);
    } else {
      await _api.removeCircleMember(_token, c.id);
    }
    await _ref.read(circleLinksProvider.notifier).unlink(c.id);
    _ref.read(circlesProvider.notifier).drop(c.id);
  }

  Future<void> remove(ReadingCircle c, CircleMember m) async {
    await _api.removeCircleMember(_token, c.id, userId: m.userId);
    await _ref.read(circlesProvider.notifier).refresh();
  }

  /// Sends progress for every linked book whose pages changed since last sent.
  Future<void> pushProgress() async {
    final api = _ref.read(remoteApiProvider);
    final session = _ref.read(sessionProvider).value;
    if (api == null || session == null) return;
    final books = {for (final b in _ref.read(booksProvider).value ?? const <Book>[]) b.id: b};
    for (final MapEntry(key: circleId, value: bookId) in _ref.read(circleLinksProvider).entries) {
      final b = books[bookId];
      if (b == null || _sent(circleId) == b.pagesRead) continue;
      try {
        final c = await api.setCircleProgress(session.token, circleId, b.pagesRead);
        await _remember(circleId, b.pagesRead);
        _ref.read(circlesProvider.notifier).put(c);
      } on RemoteException catch (e) {
        // The circle ended, or the user is no longer in it.
        if (e.status != 404) rethrow;
        await _ref.read(circleLinksProvider.notifier).unlink(circleId);
        _ref.read(circlesProvider.notifier).drop(circleId);
      }
    }
  }

  int? _sent(int circleId) => _ref.read(sharedPreferencesProvider).getInt('circles.sent.$circleId');
  Future<void> _remember(int circleId, int pages) =>
      _ref.read(sharedPreferencesProvider).setInt('circles.sent.$circleId', pages);
}

final circleActionsProvider = Provider(CircleActions.new);

/// Reports reading to the circles as soon as it is logged. Watched by the
/// home shell; failures (offline) are retried on the next change.
final circleProgressSyncProvider = Provider<void>((ref) {
  ref.watch(booksProvider);
  ref.watch(circleLinksProvider);
  if (ref.watch(sessionProvider).value == null) return;
  unawaited(ref.read(circleActionsProvider).pushProgress().catchError((_) {}));
});
