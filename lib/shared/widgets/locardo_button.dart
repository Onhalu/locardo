import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../core/theme/color_adjust.dart';

enum LocardoButtonVariant { primary, secondary, tertiary }

/// Text button with the six interaction states from the design system.
class LocardoButton extends StatefulWidget {
  const LocardoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = LocardoButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.autofocus = false,
    this.lockAfterPress = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final LocardoButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool autofocus;

  /// When true (the default), a successful tap disables further taps so a
  /// round cannot be answered twice. Share and form actions set this false.
  final bool lockAfterPress;

  @override
  State<LocardoButton> createState() => _LocardoButtonState();
}

class _LocardoButtonState extends State<LocardoButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;
  bool _locked = false;

  bool get _enabled => widget.onPressed != null && !widget.loading && !_locked;

  void _activate() {
    if (!_enabled) return;
    if (widget.lockAfterPress) _locked = true;
    widget.onPressed!();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final (fill, border, labelColor) = switch (widget.variant) {
      LocardoButtonVariant.primary => (
        _hovered && enabled ? lighten(BrandColors.forest) : BrandColors.forest,
        null,
        BrandColors.cream,
      ),
      LocardoButtonVariant.secondary => (
        _hovered && enabled
            ? Color.alphaBlend(
                BrandColors.sage.withValues(alpha: 0.12),
                BrandColors.neutral,
              )
            : BrandColors.neutral,
        Border.all(color: BrandColors.forest, width: 1.5),
        BrandColors.forest,
      ),
      LocardoButtonVariant.tertiary => (
        _hovered && enabled
            ? Color.alphaBlend(
                BrandColors.sage.withValues(alpha: 0.12),
                BrandColors.cream,
              )
            : BrandColors.cream.withValues(alpha: 0),
        null,
        BrandColors.forest,
      ),
    };

    final labelStyle =
        onest(
          fontSize: 16,
          weight: FontWeight.w600,
          color: labelColor,
          height: 1.2,
        ).copyWith(
          decoration:
              widget.variant == LocardoButtonVariant.tertiary &&
                  (_hovered || _focused)
              ? TextDecoration.underline
              : TextDecoration.none,
          decorationColor: BrandColors.forest,
        );

    final child = widget.loading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: widget.variant == LocardoButtonVariant.primary
                  ? BrandColors.cream
                  : BrandColors.forest,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 20, color: labelColor),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: labelStyle,
                ),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: Opacity(
        opacity: widget.onPressed == null ? 0.45 : 1,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (_) {
            if (enabled) setState(() => _hovered = true);
          },
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: Focus(
            autofocus: widget.autofocus,
            onFocusChange: (focused) => setState(() => _focused = focused),
            child: AnimatedScale(
              scale: _pressed && enabled ? 0.97 : 1,
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOut,
              child: Listener(
                onPointerDown: enabled
                    ? (_) => setState(() => _pressed = true)
                    : null,
                onPointerUp: (_) => setState(() => _pressed = false),
                onPointerCancel: (_) => setState(() => _pressed = false),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: _focused
                        ? Border.all(color: BrandColors.forest, width: 2)
                        : null,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(_focused ? 2 : 0),
                    child: Material(
                      color: fill,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: border == null
                            ? BorderSide.none
                            : const BorderSide(
                                color: BrandColors.forest,
                                width: 1.5,
                              ),
                      ),
                      child: InkWell(
                        onTap: enabled ? _activate : null,
                        borderRadius: BorderRadius.circular(12),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            child: child,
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
    );
  }
}
