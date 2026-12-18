import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../data/map_parser.dart';
import '../../l10n/app_localizations.dart';

class MapPlace {
  const MapPlace({
    required this.number,
    required this.location,
    required this.region,
  });

  final int number;
  final GeoPoint location;
  final String region;
}

/// Map of Czech regions with the places of one challenge. Places are joined in
/// the order of the cards; [transitionsValid] marks each leg as valid or not.
///
/// Must only be shown after the player has answered: it reveals the zones.
class CzMap extends StatefulWidget {
  const CzMap({
    super.key,
    required this.regions,
    required this.places,
    required this.transitionsValid,
  });

  final List<RegionShape> regions;
  final List<MapPlace> places;
  final List<bool> transitionsValid;

  @override
  State<CzMap> createState() => _CzMapState();
}

class _CzMapState extends State<CzMap> {
  String? _selectedRegion;
  late _Projection _projection = _Projection.of(widget.regions);
  Offset? _down;
  Path? _country;
  Size? _countrySize;

  @override
  void didUpdateWidget(CzMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.regions != widget.regions) {
      _projection = _Projection.of(widget.regions);
      _country = null;
    }
  }

  Path _countryPath(Size size) {
    if (_country != null && _countrySize == size) return _country!;
    var path = Path();
    var first = true;
    for (final region in widget.regions) {
      final regionPath = _projection.pathOf(region, size);
      path = first
          ? regionPath
          : Path.combine(PathOperation.union, path, regionPath);
      first = false;
    }
    _country = path;
    _countrySize = size;
    return path;
  }

  void _handleTap(Offset position, Size size) {
    String? hit;
    for (final region in widget.regions) {
      if (_projection.pathOf(region, size).contains(position)) {
        hit = region.name;
        break;
      }
    }
    setState(() => _selectedRegion = hit == _selectedRegion ? null : hit);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final highlighted = widget.places.map((p) => p.region).toSet();
    final selected = widget.regions
        .where((r) => r.name == _selectedRegion)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 22),
          child: Text(
            selected == null
                ? l10n.mapHint
                : l10n.mapRegionInfo(
                    selected.name,
                    selected.zone,
                    l10n.zoneName(selected.zone),
                  ),
            maxLines: 2,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: selected == null ? FontWeight.w400 : FontWeight.w600,
              color: BrandColors.forest,
            ),
          ),
        ),
        AspectRatio(
          aspectRatio: _projection.aspectRatio,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              return Semantics(
                label: l10n.mapSemantics,
                child: GestureDetector(
                  onTapDown: (details) => _down = details.localPosition,
                  onTapCancel: () => _down = null,
                  onTapUp: (details) {
                    final origin = _down;
                    _down = null;
                    if (origin == null) return;
                    if ((details.localPosition - origin).distance >
                        kTouchSlop) {
                      return;
                    }
                    _handleTap(details.localPosition, size);
                  },
                  child: CustomPaint(
                    size: size,
                    painter: _MapPainter(
                      projection: _projection,
                      regions: widget.regions,
                      country: _countryPath(size),
                      highlighted: highlighted,
                      selected: _selectedRegion,
                      places: widget.places,
                      transitionsValid: widget.transitionsValid,
                      labelStyle: jakarta(
                        fontSize: 12,
                        weight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('${l10n.zonesLegend}:', style: theme.textTheme.bodySmall),
            for (var zone = 1; zone <= 4; zone++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: mapZoneFill(zone),
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: BrandColors.forest),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      'Z$zone ${l10n.zoneName(zone)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: BrandColors.forest,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Simple equirectangular projection scaled by cos(latitude), which is
/// accurate enough for a country the size of Czechia.
class _Projection {
  _Projection(this.minX, this.minY, this.maxX, this.maxY);

  factory _Projection.of(List<RegionShape> regions) {
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final region in regions) {
      for (final polygon in region.polygons) {
        for (final point in polygon.first) {
          final p = _raw(point);
          minX = min(minX, p.dx);
          maxX = max(maxX, p.dx);
          minY = min(minY, p.dy);
          maxY = max(maxY, p.dy);
        }
      }
    }
    return _Projection(minX, minY, maxX, maxY);
  }

  static final _lonScale = cos(49.8 * pi / 180);
  static const _padding = 10.0;

  final double minX, minY, maxX, maxY;
  final Map<(String, Size), Path> _paths = {};

  static Offset _raw(GeoPoint p) => Offset(p.lon * _lonScale, -p.lat);

  double get aspectRatio => (maxX - minX) / (maxY - minY);

  Offset toScreen(GeoPoint point, Size size) {
    final scale = min(
      (size.width - 2 * _padding) / (maxX - minX),
      (size.height - 2 * _padding) / (maxY - minY),
    );
    final raw = _raw(point);
    final dx = (size.width - (maxX - minX) * scale) / 2;
    final dy = (size.height - (maxY - minY) * scale) / 2;
    return Offset(dx + (raw.dx - minX) * scale, dy + (raw.dy - minY) * scale);
  }

  Path pathOf(RegionShape region, Size size) {
    if (_paths.isNotEmpty && _paths.keys.first.$2 != size) _paths.clear();
    return _paths.putIfAbsent((region.name, size), () {
      final path = Path()..fillType = PathFillType.evenOdd;
      for (final polygon in region.polygons) {
        for (final ring in polygon) {
          path.addPolygon([for (final p in ring) toScreen(p, size)], true);
        }
      }
      return path;
    });
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.projection,
    required this.regions,
    required this.country,
    required this.highlighted,
    required this.selected,
    required this.places,
    required this.transitionsValid,
    required this.labelStyle,
  });

  final _Projection projection;
  final List<RegionShape> regions;
  final Path country;
  final Set<String> highlighted;
  final String? selected;
  final List<MapPlace> places;
  final List<bool> transitionsValid;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    for (final region in regions) {
      final path = projection.pathOf(region, size);
      canvas.drawPath(path, Paint()..color = mapZoneFill(region.zone));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = BrandColors.forest.withValues(alpha: 0.4),
      );
    }
    canvas.drawPath(
      country,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = BrandColors.forest,
    );
    for (final region in regions) {
      final path = projection.pathOf(region, size);
      final isSelected = region.name == selected;
      final isHighlighted = highlighted.contains(region.name);
      if (isHighlighted) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = BrandColors.forest,
        );
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = BrandColors.neutral,
        );
      }
      if (isSelected) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = BrandColors.forest,
        );
      }
    }

    final points = [
      for (final p in places) projection.toScreen(p.location, size),
    ];
    const radius = 11.0;
    for (var i = 0; i + 1 < points.length; i++) {
      final valid = i < transitionsValid.length && transitionsValid[i];
      _drawLeg(canvas, points[i], points[i + 1], valid, radius);
    }
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(
        points[i],
        radius,
        Paint()..color = BrandColors.neutral,
      );
      canvas.drawCircle(
        points[i],
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = BrandColors.forest,
      );
      _drawText(
        canvas,
        '${places[i].number}',
        points[i],
        labelStyle.copyWith(color: BrandColors.forest),
      );
    }
  }

  void _drawLeg(
    Canvas canvas,
    Offset from,
    Offset to,
    bool valid,
    double radius,
  ) {
    final vector = to - from;
    final length = vector.distance;
    if (length < radius * 2) return;
    final direction = vector / length;
    final start = from + direction * radius;
    final end = to - direction * (radius + 2);
    final style = MapLegStyle.forTransition(valid);
    final paint = Paint()
      ..color = style.color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    if (!style.dashed) {
      canvas.drawLine(start, end, paint);
    } else {
      final total = (end - start).distance;
      for (var d = 0.0; d < total; d += 10) {
        canvas.drawLine(
          start + direction * d,
          start + direction * min(d + 5, total),
          paint,
        );
      }
    }

    final normal = Offset(-direction.dy, direction.dx);
    final arrow = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        (end - direction * 9 + normal * 5).dx,
        (end - direction * 9 + normal * 5).dy,
      )
      ..lineTo(
        (end - direction * 9 - normal * 5).dx,
        (end - direction * 9 - normal * 5).dy,
      )
      ..close();
    canvas.drawPath(arrow, Paint()..color = style.color);

    final middle = Offset.lerp(start, end, 0.5)!;
    canvas.drawCircle(middle, 8, Paint()..color = style.color);
    _drawText(
      canvas,
      valid ? '✓' : '✗',
      middle,
      labelStyle.copyWith(
        color: BrandColors.cream,
        fontWeight: FontWeight.w800,
        fontSize: 11,
      ),
    );
  }

  void _drawText(Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.selected != selected ||
      old.places != places ||
      old.transitionsValid != transitionsValid ||
      old.highlighted.length != highlighted.length ||
      !old.highlighted.containsAll(highlighted);
}
