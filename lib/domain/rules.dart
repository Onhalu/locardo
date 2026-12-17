import 'game_card.dart';

/// One left → right step between neighbouring cards.
class Transition<T extends Profiled> {
  const Transition(this.from, this.to);

  final T from;
  final T to;

  /// Rule I: never back to the west. Staying and skipping zones is allowed.
  bool get zoneOk => to.zone >= from.zone;

  /// Rule II: neighbouring elevation categories may differ by at most one.
  bool get elevationOk => (to.elevation - from.elevation).abs() <= 1;

  bool get isValid => zoneOk && elevationOk;

  int get violationCount => (zoneOk ? 0 : 1) + (elevationOk ? 0 : 1);
}

List<Transition<T>> transitionsOf<T extends Profiled>(List<T> cards) => [
  for (var i = 0; i + 1 < cards.length; i++)
    Transition<T>(cards[i], cards[i + 1]),
];

/// A row is correct when every neighbouring pair satisfies both rules.
bool isValidSequence(List<Profiled> cards) {
  if (cards.length < 2) {
    throw ArgumentError.value(cards.length, 'cards', 'needs at least 2 cards');
  }
  return transitionsOf(cards).every((t) => t.isValid);
}

/// Total number of violated conditions across all transitions.
int violationCount(List<Profiled> cards) =>
    transitionsOf(cards).fold(0, (sum, t) => sum + t.violationCount);
