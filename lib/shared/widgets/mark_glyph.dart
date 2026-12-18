import 'package:material_ui/material_ui.dart';

/// A check or a cross drawn as vectors.
///
/// Answer buttons, reveal badges and the how-to marks use this instead of
/// [Icons.check] / [Icons.close]. Those glyphs live in
/// `MaterialIcons-Regular.otf`, which iOS Safari has rendered blank when the
/// font file or `FontManifest.json` was served from a stale WEDOS or service
/// worker cache. A [CustomPainter] stroke does not depend on that font.
enum MarkKind { check, cross }

class MarkGlyph extends StatelessWidget {
  const MarkGlyph({
    super.key,
    required this.kind,
    required this.size,
    this.color = Colors.white,
    this.strokeWidth,
    this.semanticLabel,
  });

  final MarkKind kind;
  final double size;
  final Color color;

  /// Null uses a bold stroke about 12% of [size], clamped to 2–4 px.
  final double? strokeWidth;
  final String? semanticLabel;

  double get _stroke => strokeWidth ?? (size * 0.12).clamp(2.0, 4.0);

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MarkPainter(kind: kind, color: color, strokeWidth: _stroke),
      ),
    );
    final label = semanticLabel;
    if (label == null) return mark;
    return Semantics(label: label, child: mark);
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({
    required this.kind,
    required this.color,
    required this.strokeWidth,
  });

  final MarkKind kind;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final side = size.shortestSide;
    final inset = strokeWidth / 2 + side * 0.08;
    final left = inset;
    final top = inset;
    final right = side - inset;
    final bottom = side - inset;
    final width = right - left;
    final height = bottom - top;

    if (kind == MarkKind.check) {
      final path = Path()
        ..moveTo(left + width * 0.05, top + height * 0.52)
        ..lineTo(left + width * 0.38, top + height * 0.86)
        ..lineTo(left + width * 1.0, top + height * 0.12);
      canvas.drawPath(path, paint);
      return;
    }

    canvas.drawLine(Offset(left, top), Offset(right, bottom), paint);
    canvas.drawLine(Offset(right, top), Offset(left, bottom), paint);
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
