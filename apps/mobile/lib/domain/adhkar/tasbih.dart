import '../events/act_event.dart';
import '../shared/local_date.dart';

/// Phrases offered by the tasbih. Their words are UI strings.
enum TasbihPhrase { subhanallah, alhamdulillah, allahuakbar, tahlil, istighfar, salawat, hawqala, free }

/// How many times a round asks for; `null` counts without end.
const tasbihTargets = <int?>[33, 99, 100, 1000, null];

/// Set ids of tasbih sessions in the event log start with this.
const tasbihSetPrefix = 'tasbih:';

String tasbihSetId(TasbihPhrase p) => '$tasbihSetPrefix${p.name}';

/// A tasbih in progress. Every completed round, and whatever is left
/// unfinished when the user stops, is recorded as a dhikr session.
class TasbihCounter {
  TasbihCounter({this.target = 33});

  int? target;
  int count = 0;
  int rounds = 0;

  /// Counts one. Returns true when this completes a round, which starts the
  /// next one from zero.
  bool tap() {
    count++;
    if (target case final t? when count >= t) {
      count = 0;
      rounds++;
      return true;
    }
    return false;
  }

  void undo() {
    if (count > 0) count--;
  }

  /// Clears the count and returns what had not been recorded yet.
  int take() {
    final n = count;
    count = 0;
    return n;
  }

  void setTarget(int? t) {
    target = t;
    if (t != null && count >= t) count = 0;
  }
}

/// Tasbih said on [day], from the event log.
int tasbihOn(Iterable<ActEvent> events, LocalDate day) => [
      for (final e in events)
        if (e.localDate == day)
          if (e.payload case DhikrSessionCompleted(:final setId, :final count) when setId.startsWith(tasbihSetPrefix))
            count,
    ].fold(0, (a, b) => a + b);
