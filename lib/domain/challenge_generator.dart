import 'dart:collection';
import 'dart:math';

import '../core/game_config.dart';
import 'game_card.dart';
import 'rules.dart';

class Challenge {
  Challenge(List<GameCard> cards)
    : cards = List.unmodifiable(cards),
      isValid = isValidSequence(cards);

  final List<GameCard> cards;

  /// Expected answer: whether the row is in a correct order.
  final bool isValid;

  List<Transition<GameCard>> get transitions => transitionsOf(cards);

  String get key => cards.map((c) => c.id).join('-');
}

/// Produces balanced challenges: roughly [GameConfig.validShare] of them are
/// valid regardless of how rare valid rows are among random combinations.
///
/// Profile sequences are sampled uniformly and filtered by their violation
/// count, then concrete cards are drawn for each profile.
class ChallengeGenerator {
  ChallengeGenerator({
    required List<GameCard> cards,
    this.config = const GameConfig(),
    Random? random,
  }) : _random = random ?? Random() {
    for (final card in cards) {
      _byProfile.putIfAbsent(card.profile, () => []).add(card);
    }
    _profiles = _byProfile.keys.toList();
    if (_profiles.isEmpty) {
      throw ArgumentError.value(cards, 'cards', 'must not be empty');
    }
  }

  final GameConfig config;
  final Random _random;
  final Map<Profile, List<GameCard>> _byProfile = {};
  late final List<Profile> _profiles;

  final Set<String> _seenKeys = {};
  final Queue<int> _recentCardIds = Queue();
  bool? _lastAnswer;
  int _sameAnswerRun = 0;

  static const _maxAttempts = 400;

  /// Forget session history (call when a new game starts).
  void reset() {
    _seenKeys.clear();
    _recentCardIds.clear();
    _lastAnswer = null;
    _sameAnswerRun = 0;
  }

  int cardCountForScore(int score) {
    if (score < config.threeCardsFromScore) return 2;
    return _random.nextDouble() < config.threeCardShare ? 3 : 2;
  }

  Challenge next(int score) {
    final count = cardCountForScore(score);
    var wantValid = _random.nextDouble() < config.validShare;
    if (_sameAnswerRun >= config.maxSameAnswerRun && wantValid == _lastAnswer) {
      wantValid = !wantValid;
    }
    final subtle = _random.nextDouble() < config.subtleInvalidShare;

    bool accepts(int violations) {
      if (wantValid) return violations == 0;
      return subtle ? violations == 1 : violations >= 2;
    }

    Challenge? fallback;
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final profiles = _sampleProfiles(count, accepts);
      if (profiles == null) break;
      final challenge = Challenge(_pickCards(profiles));
      if (!_seenKeys.contains(challenge.key)) {
        _remember(challenge);
        return challenge;
      }
      fallback ??= challenge;
    }
    // Only reachable with a tiny or degenerate card set.
    final challenge = fallback ?? Challenge(_pickCards(_randomProfiles(count)));
    _remember(challenge);
    return challenge;
  }

  List<Profile>? _sampleProfiles(int count, bool Function(int) accepts) {
    for (var i = 0; i < _maxAttempts; i++) {
      final profiles = _randomProfiles(count);
      if (!_hasEnoughCards(profiles)) continue;
      if (accepts(violationCount(profiles))) return profiles;
    }
    return null;
  }

  List<Profile> _randomProfiles(int count) => [
    for (var i = 0; i < count; i++)
      _profiles[_random.nextInt(_profiles.length)],
  ];

  bool _hasEnoughCards(List<Profile> profiles) {
    final needed = <Profile, int>{};
    for (final p in profiles) {
      needed[p] = (needed[p] ?? 0) + 1;
    }
    return needed.entries.every((e) => _byProfile[e.key]!.length >= e.value);
  }

  List<GameCard> _pickCards(List<Profile> profiles) {
    final picked = <GameCard>[];
    for (final profile in profiles) {
      final unused = _byProfile[profile]!
          .where((c) => !picked.contains(c))
          .toList();
      final fresh = unused
          .where((c) => !_recentCardIds.contains(c.id))
          .toList();
      final pool = fresh.isNotEmpty ? fresh : unused;
      picked.add(pool[_random.nextInt(pool.length)]);
    }
    return picked;
  }

  void _remember(Challenge challenge) {
    _seenKeys.add(challenge.key);
    for (final card in challenge.cards) {
      _recentCardIds.addLast(card.id);
    }
    while (_recentCardIds.length > config.recentCardWindow) {
      _recentCardIds.removeFirst();
    }
    if (challenge.isValid == _lastAnswer) {
      _sameAnswerRun++;
    } else {
      _lastAnswer = challenge.isValid;
      _sameAnswerRun = 1;
    }
  }
}
