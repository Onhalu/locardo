import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../domain/challenge_generator.dart';
import '../../services/analytics_service.dart';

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
    required this.lives,
    this.answer,
    this.newRecord = false,
    this.timedOut = false,
  });

  final Challenge challenge;
  final int score;
  final GamePhase phase;

  /// Remaining lives in this run. Starts at [GameConfig.maxLives].
  final int lives;

  /// What the player answered: true = "correct order". Null after a timeout.
  final bool? answer;
  final bool newRecord;

  /// True when the round ended because the 15-second timer reached zero.
  final bool timedOut;

  bool get answeredCorrectly => answer == challenge.isValid;

  /// After a reveal the player may continue while a life remains, even if
  /// the last answer was wrong or the round timed out.
  bool get canContinue => answeredCorrectly || lives > 0;

  GameState copyWith({
    Challenge? challenge,
    int? score,
    GamePhase? phase,
    int? lives,
    bool? answer,
    bool? newRecord,
    bool? timedOut,
  }) => GameState(
    challenge: challenge ?? this.challenge,
    score: score ?? this.score,
    phase: phase ?? this.phase,
    lives: lives ?? this.lives,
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
    lives: ref.read(gameConfigProvider).maxLives,
    phase: GamePhase.deciding,
  );

  void newGame() {
    _generator.reset();
    state = _fresh();
    ref
        .read(analyticsProvider.notifier)
        .trackGameStart(language: ref.read(localeProvider).languageCode);
  }

  Future<void> answer(bool saysValid) async {
    if (state.phase != GamePhase.deciding) return;
    final correct = saysValid == state.challenge.isValid;
    final lives = correct ? state.lives : state.lives - 1;
    state = GameState(
      challenge: state.challenge,
      score: correct ? state.score + 1 : state.score,
      lives: lives,
      phase: GamePhase.revealed,
      answer: saysValid,
    );
    if (!correct && lives <= 0) {
      await _submitRecordIfRunEnded();
    }
  }

  void next() {
    if (state.phase != GamePhase.revealed) return;
    if (state.canContinue) {
      state = GameState(
        challenge: _generator.next(state.score),
        score: state.score,
        lives: state.lives,
        phase: GamePhase.deciding,
      );
    } else {
      state = state.copyWith(phase: GamePhase.over);
      ref.read(analyticsProvider.notifier).trackGameOver(
        score: state.score,
        language: ref.read(localeProvider).languageCode,
        timedOut: state.timedOut,
      );
    }
  }

  /// Costs one life when the per-round countdown hits zero. Score stays put.
  /// With a life remaining the cards, explanation and map are revealed so the
  /// player can continue; the last life ends the run on Game Over.
  Future<void> timeout() async {
    if (state.phase != GamePhase.deciding) return;
    final lives = state.lives - 1;
    if (lives > 0) {
      state = GameState(
        challenge: state.challenge,
        score: state.score,
        lives: lives,
        phase: GamePhase.revealed,
        timedOut: true,
      );
      return;
    }
    state = GameState(
      challenge: state.challenge,
      score: state.score,
      lives: 0,
      phase: GamePhase.over,
      timedOut: true,
    );
    ref.read(analyticsProvider.notifier).trackGameOver(
      score: state.score,
      language: ref.read(localeProvider).languageCode,
      timedOut: true,
    );
    await _submitRecordIfRunEnded();
  }

  Future<void> _submitRecordIfRunEnded() async {
    final record = await ref
        .read(bestStreakProvider.notifier)
        .submit(state.score);
    if (state.lives <= 0) {
      state = state.copyWith(newRecord: record);
    }
  }
}

final gameControllerProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);
