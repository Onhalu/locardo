/// Tunable gameplay parameters (see instruction.md, section 5).
class GameConfig {
  const GameConfig({
    this.threeCardsFromScore = 10,
    this.threeCardShare = 0.5,
    this.validShare = 0.5,
    this.subtleInvalidShare = 0.7,
    this.recentCardWindow = 12,
    this.maxSameAnswerRun = 4,
    this.flipDuration = const Duration(milliseconds: 420),
    this.timerFromStreak = 5,
    this.roundTimeLimit = const Duration(seconds: 15),
    this.timerWarningSeconds = 5,
    this.maxLives = 2,
  });

  /// Below this score every challenge has two cards.
  final int threeCardsFromScore;

  /// Share of three-card challenges once [threeCardsFromScore] is reached.
  final double threeCardShare;

  /// Share of challenges whose correct answer is "correct order".
  final double validShare;

  /// Share of invalid challenges with exactly one violated condition.
  /// The rest violate two or more conditions.
  final double subtleInvalidShare;

  /// Cards shown in this many most recent card slots are avoided when possible.
  final int recentCardWindow;

  /// Longest allowed run of challenges with the same expected answer.
  final int maxSameAnswerRun;

  final Duration flipDuration;

  /// Countdown starts on deciding rounds once the streak reaches this value.
  final int timerFromStreak;

  /// Time allowed for each timed round.
  final Duration roundTimeLimit;

  /// Remaining seconds at which the countdown turns to the warning color.
  final int timerWarningSeconds;

  /// Lives granted at the start of each run. A wrong answer or a timeout
  /// costs one life; the run ends when the last life is lost.
  final int maxLives;
}
