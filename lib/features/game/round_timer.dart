import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';

/// Formats remaining seconds as `0:15` … `0:00` with a two-digit seconds field.
String formatRoundTimer(int remainingSeconds) {
  final clamped = remainingSeconds.clamp(0, 99);
  return '0:${clamped.toString().padLeft(2, '0')}';
}

/// App-bar countdown shown next to the streak once timed rounds begin.
class RoundTimerChip extends StatelessWidget {
  const RoundTimerChip({
    super.key,
    required this.remainingSeconds,
    required this.paused,
    this.warningSeconds = 5,
  });

  final int remainingSeconds;
  final bool paused;
  final int warningSeconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final warning = remainingSeconds <= warningSeconds;
    final color = warning ? BrandColors.gold : BrandColors.cream;
    final label = formatRoundTimer(remainingSeconds);
    return Semantics(
      liveRegion: true,
      label: l10n.roundTimerSemantics(remainingSeconds),
      child: Opacity(
        opacity: paused ? 0.72 : 1,
        child: DecoratedBox(
          key: const Key('round-timer'),
          decoration: BoxDecoration(
            color: warning
                ? BrandColors.terracotta.withValues(alpha: 0.28)
                : BrandColors.forest.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.85)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(label, style: onestFigures(fontSize: 18, color: color)),
          ),
        ),
      ),
    );
  }
}

/// Owns the 15-second per-round countdown. Pause, reset and dispose are
/// driven by the game screen from [GamePhase] and the current streak.
class RoundTimerController extends ChangeNotifier {
  RoundTimerController({required this.limit, required this.onTimeout});

  final Duration limit;
  final VoidCallback onTimeout;

  Timer? _ticker;
  int _remaining = 0;
  bool _running = false;
  bool _paused = false;
  bool _disposed = false;

  int get remainingSeconds => _remaining;
  bool get isRunning => _running;
  bool get isPaused => _paused;
  bool get isActive => _running || _paused;

  void start() {
    if (_disposed) return;
    _cancelTicker();
    _remaining = limit.inSeconds;
    _running = true;
    _paused = false;
    _armTicker();
    notifyListeners();
  }

  void pause() {
    if (_disposed || !_running) return;
    _cancelTicker();
    _running = false;
    _paused = true;
    notifyListeners();
  }

  void resume() {
    if (_disposed || !_paused) return;
    _cancelTicker();
    _running = true;
    _paused = false;
    _armTicker();
    notifyListeners();
  }

  void resetAndStart() => start();

  void stop() {
    if (_disposed) return;
    _cancelTicker();
    _running = false;
    _paused = false;
    _remaining = 0;
    notifyListeners();
  }

  void _armTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_disposed || !_running) return;
      if (_remaining <= 1) {
        _remaining = 0;
        _running = false;
        _paused = false;
        _cancelTicker();
        notifyListeners();
        onTimeout();
        return;
      }
      _remaining -= 1;
      notifyListeners();
    });
  }

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelTicker();
    super.dispose();
  }
}
