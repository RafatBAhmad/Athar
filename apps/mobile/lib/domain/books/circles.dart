/// A member of a reading circle, as every member sees them.
class CircleMember {
  const CircleMember({
    required this.userId,
    required this.name,
    required this.pagesRead,
    required this.updatedAt,
    this.isLeader = false,
    this.isMe = false,
  });

  final int userId;
  final String name;
  final int pagesRead;
  final DateTime updatedAt;
  final bool isLeader;
  final bool isMe;

  factory CircleMember.fromJson(Map<String, Object?> j) => CircleMember(
        userId: j['userId']! as int,
        name: j['name']! as String,
        pagesRead: j['pagesRead']! as int,
        updatedAt: DateTime.parse(j['updatedAt']! as String),
        isLeader: (j['isLeader'] as bool?) ?? false,
        isMe: (j['isMe'] as bool?) ?? false,
      );
}

/// A group reading one book together. Its leader shares the [code].
class ReadingCircle {
  const ReadingCircle({
    required this.id,
    required this.code,
    required this.name,
    required this.bookTitle,
    required this.bookAuthor,
    required this.totalPages,
    required this.isLeader,
    required this.members,
  });

  final int id;
  final String code;
  final String name;
  final String bookTitle;
  final String bookAuthor;
  final int totalPages;

  /// Whether the signed-in user leads it.
  final bool isLeader;

  /// Furthest read first.
  final List<CircleMember> members;

  CircleMember? get me => members.where((m) => m.isMe).firstOrNull;

  double progressOf(CircleMember m) => totalPages == 0 ? 0 : (m.pagesRead / totalPages).clamp(0, 1);

  /// The page the circle has reached on average, rounded down.
  int get averagePages =>
      members.isEmpty ? 0 : members.map((m) => m.pagesRead).reduce((a, b) => a + b) ~/ members.length;

  factory ReadingCircle.fromJson(Map<String, Object?> j) => ReadingCircle(
        id: j['id']! as int,
        code: j['code']! as String,
        name: j['name']! as String,
        bookTitle: j['bookTitle']! as String,
        bookAuthor: (j['bookAuthor'] as String?) ?? '',
        totalPages: j['totalPages']! as int,
        isLeader: (j['isLeader'] as bool?) ?? false,
        members: [
          for (final m in (j['members'] as List? ?? const [])) CircleMember.fromJson((m as Map).cast()),
        ]..sort((a, b) => b.pagesRead.compareTo(a.pagesRead)),
      );
}

/// What a person types as a circle code: case, spaces and dashes do not
/// matter, and letters that look alike are not used.
String normaliseCircleCode(String s) => s.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');

bool isCircleCode(String s) => RegExp(r'^[A-Z2-9]{6}$').hasMatch(normaliseCircleCode(s));

/// Circle ids linked to books on this phone, stored as `circleId:bookId`.
Map<int, String> parseCircleLinks(List<String> raw) => {
      for (final s in raw)
        if (s.split(':') case [final c, final b] when int.tryParse(c) != null && b.isNotEmpty) int.parse(c): b,
    };

List<String> encodeCircleLinks(Map<int, String> links) => [for (final e in links.entries) '${e.key}:${e.value}'];
