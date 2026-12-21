import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/challenge_generator.dart';

enum GamePhase {
  /// Cards face up, hidden attributes not revealed, waiting for an answer.
  deciding,

  /// Answer submitted, cards flipped, explanation and map visible.
  revealed,

  /// Streak ended, Game Over is shown.
  over,
}

class GameState {
  const GameState({
    required this.challenge,
    required this.score,
    required this.phase,
    this.answer,
    this.newRecord = false,
    this.timedOut = false,
  });

  final Challenge challenge;
  final int score;
  final GamePhase phase;

  /// What the player answered: true = "correct order".
  final bool? answer;
  final bool newRecord;

  /// True when the round ended because the 60-second timer reached zero.
  final bool timedOut;

  bool get answeredCorrectly => answer == challenge.isValid;

  GameState copyWith({
    Challenge? challenge,
    int? score,
    GamePhase? phase,
    bool? answer,
    bool? newRecord,
    bool? timedOut,
  }) => GameState(
    challenge: challenge ?? this.challenge,
    score: score ?? this.score,
    phase: phase ?? this.phase,
    answer: answer ?? this.answer,
    newRecord: newRecord ?? this.newRecord,
    timedOut: timedOut ?? this.timedOut,
  );
}

class GameController extends Notifier<GameState> {
  late ChallengeGenerator _generator;

  @override
  GameState build() {
    _generator = ChallengeGenerator(
      cards: ref.watch(gameDataProvider).cards,
      config: ref.watch(gameConfigProvider),
    );
    return _fresh();
  }

  GameState _fresh() => GameState(
    challenge: _generator.next(0),
    score: 0,
    phase: GamePhase.deciding,
  );

  void newGame() {
    _generator.reset();
    state = _fresh();
  }

  Future<void> answer(bool saysValid) async {
    if (state.phase != GamePhase.deciding) return;
    final correct = saysValid == state.challenge.isValid;
    state = GameState(
      challenge: state.challenge,
      score: correct ? state.score + 1 : state.score,
      phase: GamePhase.revealed,
      answer: saysValid,
    );
    if (!correct) {
      final record = await ref
          .read(bestStreakProvider.notifier)
          .submit(state.score);
      state = state.copyWith(newRecord: record);
    }
  }

  void next() {
    if (state.phase != GamePhase.revealed) return;
    if (state.answeredCorrectly) {
      state = GameState(
        challenge: _generator.next(state.score),
        score: state.score,
        phase: GamePhase.deciding,
      );
    } else {
      state = state.copyWith(phase: GamePhase.over);
    }
  }

  /// Ends the run when the per-round countdown hits zero. Score stays put,
  /// matching a wrong answer, and the summary screen is shown immediately.
  Future<void> timeout() async {
    if (state.phase != GamePhase.deciding) return;
    state = GameState(
      challenge: state.challenge,
      score: state.score,
      phase: GamePhase.over,
      timedOut: true,
    );
    final record = await ref
        .read(bestStreakProvider.notifier)
        .submit(state.score);
    if (state.phase == GamePhase.over && state.timedOut) {
      state = state.copyWith(newRecord: record);
    }
  }
}

final gameControllerProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);
