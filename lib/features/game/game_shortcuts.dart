import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game_controller.dart';

/// Keyboard map for the round. Active only while this focus node is focused,
/// so an open card dialog does not answer the round.
class GameShortcuts extends StatelessWidget {
  const GameShortcuts({
    super.key,
    required this.phase,
    required this.onYes,
    required this.onNo,
    required this.onAdvance,
    required this.onReplay,
    required this.child,
    this.enabled = true,
    this.focusNode,
  });

  final GamePhase phase;
  final VoidCallback onYes;
  final VoidCallback onNo;
  final VoidCallback onAdvance;
  final VoidCallback onReplay;
  final Widget child;
  final bool enabled;
  final FocusNode? focusNode;

  Map<ShortcutActivator, VoidCallback> get _bindings => switch (phase) {
    GamePhase.deciding => {
      const SingleActivator(LogicalKeyboardKey.digit1): onYes,
      const SingleActivator(LogicalKeyboardKey.arrowLeft): onYes,
      const SingleActivator(LogicalKeyboardKey.digit2): onNo,
      const SingleActivator(LogicalKeyboardKey.arrowRight): onNo,
    },
    GamePhase.revealed => {
      const SingleActivator(LogicalKeyboardKey.enter): onAdvance,
      const SingleActivator(LogicalKeyboardKey.space): onAdvance,
      const SingleActivator(LogicalKeyboardKey.arrowRight): onAdvance,
    },
    GamePhase.over => {
      const SingleActivator(LogicalKeyboardKey.enter): onReplay,
      const SingleActivator(LogicalKeyboardKey.space): onReplay,
    },
  };

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: enabled ? _bindings : const <ShortcutActivator, VoidCallback>{},
      child: Focus(
        key: const Key('game-focus'),
        focusNode: focusNode,
        autofocus: true,
        canRequestFocus: enabled,
        child: child,
      ),
    );
  }
}
