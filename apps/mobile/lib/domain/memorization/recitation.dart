import 'package:quran_data/quran_data.dart';

import '../events/act_event.dart';
import 'page_memory.dart';

/// How one ayah went when recited from memory.
enum AyahResult { correct, hesitated, mistake }

final _letter = RegExp(r'[\u0621-\u063A\u0641-\u064A\u0671-\u06D3\u06D5]');

/// Splits an ayah into the words a reciter says, verbatim: joining the
/// result with single spaces gives back [text] exactly. Waqf signs and other
/// marks that stand alone between spaces stay attached to a word, so a hint
/// never reveals a bare sign.
List<String> wordsOf(String text) {
  final words = <String>[];
  var pending = '';
  for (final token in text.split(' ')) {
    if (!_letter.hasMatch(token)) {
      // A sign after a word joins it; a sign before the first word waits for it.
      if (words.isEmpty) {
        pending = pending.isEmpty ? token : '$pending $token';
      } else {
        words[words.length - 1] = '${words.last} $token';
      }
    } else {
      words.add(pending.isEmpty ? token : '$pending $token');
      pending = '';
    }
  }
  if (pending.isNotEmpty) words.add(pending);
  return words;
}

/// One page recited from memory, ayah by ayah, like a teacher's تسميع: the
/// reciter gets the page's first word, asks for more words only when stuck,
/// reveals the ayah to check, and says how it went.
class PageRecitation {
  PageRecitation({required this.page, required this.ayat, required this.words})
      : assert(ayat.length == words.length && ayat.isNotEmpty) {
    _shown = 1; // the opening word of the page is given, as a teacher would
    _revealed = words.first.length <= 1;
  }

  /// The ayat of mushaf [page] from the verified [text]. A surah's opening
  /// basmala is not part of the test, so it is left out of the words.
  factory PageRecitation.of(int page, QuranText text) {
    final (first, last) = QuranIndex.pageRange(page);
    final ayat = [for (var i = first; i <= last; i++) i];
    return PageRecitation(
      page: page,
      ayat: ayat,
      words: [
        for (final i in ayat)
          wordsOf(text.splitBasmala(QuranIndex.refAt(i))?.$2 ?? text.atIndex(i))
      ],
    );
  }

  final int page;

  /// Global ayah indexes on the page, in order.
  final List<int> ayat;

  /// The words of each ayah, as [wordsOf] splits them.
  final List<List<String>> words;

  final Map<int, AyahResult> results = {};
  int _current = 0;
  int _shown = 0;
  bool _revealed = false;
  bool _hinted = false;

  bool get done => _current >= ayat.length;
  int get current => _current;

  /// How many words of the current ayah are visible.
  int get shownWords => _revealed ? words[_current].length : _shown;
  bool get revealed => _revealed;

  /// Whether the reciter needed a hint on the current ayah.
  bool get hinted => _hinted;

  /// Shows one more word of the current ayah. Needing it counts as a hesitation.
  void hint() {
    if (done || _revealed) return;
    _hinted = true;
    _shown++;
    if (_shown >= words[_current].length) _revealed = true;
  }

  /// Shows the whole ayah so the reciter can check themselves.
  void reveal() {
    if (!done) _revealed = true;
  }

  /// Records the current ayah and moves on. An ayah recited only after a
  /// hint counts as a hesitation even when it was then said correctly.
  void mark(AyahResult result) {
    if (done) return;
    results[ayat[_current]] =
        result == AyahResult.correct && _hinted ? AyahResult.hesitated : result;
    _current++;
    _shown = 0;
    _revealed = false;
    _hinted = false;
  }

  int get mistakes => results.values.where((r) => r == AyahResult.mistake).length;
  int get hesitations => results.values.where((r) => r == AyahResult.hesitated).length;

  ReviewGrade get grade => MemoryModel.gradeFromMistakes(mistakes, hesitations: hesitations);

  List<int> get weakAyat => [
        for (final a in ayat)
          if (results[a] case AyahResult.mistake || AyahResult.hesitated) a
      ];

  /// The review to record once the page is done.
  PageReviewed toEvent() => PageReviewed(
        page: page,
        grade: grade,
        mistakes: mistakes,
        hesitations: hesitations,
        weakAyat: weakAyat,
        detailed: true,
      );
}

/// The ayat each page was weak on in its latest recitation. A quick grade
/// without ayah detail leaves the previous list as it was.
Map<int, Set<int>> weakAyatByPage(Iterable<ActEvent> events) {
  final sorted = events.toList()..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
  final out = <int, Set<int>>{};
  for (final e in sorted) {
    if (e.payload case PageReviewed(:final page, :final weakAyat, detailed: true)) {
      if (weakAyat.isEmpty) {
        out.remove(page);
      } else {
        out[page] = weakAyat.toSet();
      }
    }
  }
  return out;
}
