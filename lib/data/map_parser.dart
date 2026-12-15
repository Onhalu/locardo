import 'dart:convert';

class GeoPoint {
  const GeoPoint(this.lat, this.lon);

  final double lat;
  final double lon;
}

class RegionShape {
  const RegionShape({
    required this.name,
    required this.zone,
    required this.polygons,
  });

  /// Czech region name as used in the card data (`kraj`).
  final String name;
  final int zone;

  /// Polygons → rings (first ring is the outline, the rest are holes).
  final List<List<List<GeoPoint>>> polygons;
}

List<RegionShape> parseRegions(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return [
    for (final region in json['regions'] as List)
      RegionShape(
        name: region['name'] as String,
        zone: region['zone'] as int,
        polygons: [
          for (final polygon in region['polygons'] as List)
            [
              for (final ring in polygon as List)
                [
                  for (final point in ring as List)
                    GeoPoint(
                      (point[1] as num).toDouble(),
                      (point[0] as num).toDouble(),
                    ),
                ],
            ],
        ],
      ),
  ];
}

/// Card id → location.
Map<int, GeoPoint> parseCoordinates(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  final coordinates = json['coordinates'] as Map<String, dynamic>;
  return {
    for (final entry in coordinates.entries)
      int.parse(entry.key): GeoPoint(
        (entry.value['lat'] as num).toDouble(),
        (entry.value['lon'] as num).toDouble(),
      ),
  };
}
