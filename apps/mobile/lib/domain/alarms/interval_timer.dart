/// Work, rest, work, rest … for a number of rounds, with no rest after the last.
enum IntervalPhase { work, rest, done }

class IntervalPlan {
  const IntervalPlan({required this.work, required this.rest, required this.rounds});
  final Duration work;
  final Duration rest;
  final int rounds;

  Duration get total => work * rounds + rest * (rounds - 1);

  /// Where the timer is [elapsed] after it started: the phase, the round
  /// (from 1) and what is left of the phase.
  ({IntervalPhase phase, int round, Duration left}) at(Duration elapsed) {
    if (elapsed >= total) return (phase: IntervalPhase.done, round: rounds, left: Duration.zero);
    final cycle = work + rest;
    final round = elapsed.inMicroseconds ~/ cycle.inMicroseconds;
    final into = elapsed - cycle * round;
    return into < work
        ? (phase: IntervalPhase.work, round: round + 1, left: work - into)
        : (phase: IntervalPhase.rest, round: round + 1, left: cycle - into);
  }

  /// Every change of phase after the start, in order, ending with done.
  List<({Duration at, IntervalPhase phase, int round})> changes() => [
        for (var r = 1; r <= rounds; r++) ...[
          if (r > 1) (at: (work + rest) * (r - 1), phase: IntervalPhase.work, round: r),
          if (r < rounds && rest > Duration.zero) (at: (work + rest) * (r - 1) + work, phase: IntervalPhase.rest, round: r),
        ],
        (at: total, phase: IntervalPhase.done, round: rounds),
      ];
}
