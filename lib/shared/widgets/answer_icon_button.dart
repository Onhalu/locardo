import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/color_adjust.dart';

enum AnswerKind { yes, no }

/// Circular yes/no control. The icon shape, the colour and the semantics
/// label each carry the meaning on their own.
class AnswerIconButton extends StatefulWidget {
  const AnswerIconButton({
    super.key,
    required this.kind,
    required this.semanticsLabel,
    required this.onPressed,
    this.shortcutHint,
  });

  final AnswerKind kind;
  final String semanticsLabel;
  final VoidCallback? onPressed;
  final String? shortcutHint;

  @override
  State<AnswerIconButton> createState() => _AnswerIconButtonState();
}

class _Hint extends StatelessWidget {
  const _Hint(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        label,
        style: jakarta(
          fontSize: 12,
          color: BrandColors.bark,
          weight: FontWeight.w500,
          height: 1,
        ),
      ),
    );
  }
}

class _AnswerIconButtonState extends State<AnswerIconButton> {
  static const _diameter = 64.0;

  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;
  bool _locked = false;

  bool get _enabled => widget.onPressed != null && !_locked;

  Color get _fill {
    final base = widget.kind == AnswerKind.yes
        ? BrandColors.answerYes
        : BrandColors.error;
    return _hovered && _enabled ? lighten(base) : base;
  }

  void _activate() {
    if (!_enabled) return;
    _locked = true;
    widget.onPressed!();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final icon = widget.kind == AnswerKind.yes
        ? Icons.check_rounded
        : Icons.close_rounded;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticsLabel,
      child: Tooltip(
        message: widget.semanticsLabel,
        excludeFromSemantics: true,
        child: Opacity(
          opacity: widget.onPressed == null ? 0.45 : 1,
          child: MouseRegion(
            cursor: enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: (_) {
              if (enabled) setState(() => _hovered = true);
            },
            onExit: (_) => setState(() {
              _hovered = false;
              _pressed = false;
            }),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.kind == AnswerKind.yes &&
                    widget.shortcutHint != null)
                  _Hint(widget.shortcutHint!),
                Focus(
                  onFocusChange: (focused) =>
                      setState(() => _focused = focused),
                  child: AnimatedScale(
                    scale: _pressed && enabled ? 0.95 : 1,
                    duration: const Duration(milliseconds: 110),
                    curve: Curves.easeOut,
                    child: Listener(
                      onPointerDown: enabled
                          ? (_) => setState(() => _pressed = true)
                          : null,
                      onPointerUp: (_) => setState(() => _pressed = false),
                      onPointerCancel: (_) => setState(() => _pressed = false),
                      child: SizedBox(
                        key: widget.kind == AnswerKind.yes
                            ? const Key('answer-yes-face')
                            : const Key('answer-no-face'),
                        width: _diameter,
                        height: _diameter,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: _focused
                                ? Border.all(
                                    color: BrandColors.forest,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(_focused ? 3 : 0),
                            child: Material(
                              color: _fill,
                              shape: const CircleBorder(),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: enabled ? _activate : null,
                                child: Center(
                                  child: ExcludeSemantics(
                                    child: Icon(
                                      icon,
                                      size: _diameter * 0.55,
                                      color: BrandColors.neutral,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.kind == AnswerKind.no && widget.shortcutHint != null)
                  _Hint(widget.shortcutHint!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
