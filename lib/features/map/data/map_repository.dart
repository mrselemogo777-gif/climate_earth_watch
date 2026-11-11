import 'package:flutter/material.dart' show DateTimeRange;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/models/district.dart';
import '../../../core/models/district_boundary.dart';
import '../../../core/network/api_client.dart';

class MapRepository {
  final ApiClient _client = ApiClient();
  List<DistrictBoundary>? _cachedBoundaries;

  Future<List<DistrictBoundary>> loadBoundaries() async {
    if (_cachedBoundaries != null) return _cachedBoundaries!;
    final raw = await rootBundle.loadString('assets/geojson/botswana_districts.geojson');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final features = json['features'] as List;

    final boundaries = <DistrictBoundary>[];
    for (final f in features) {
      final name = f['properties']['ADM1_EN'] as String;
      final geometry = f['geometry'];
      final type = geometry['type'] as String;
      final coords = geometry['coordinates'];

      final rings = <List<LatLng>>[];
      if (type == 'Polygon') {
        for (final ring in coords) {
          rings.add(_parseRing(ring));
        }
      } else if (type == 'MultiPolygon') {
        for (final poly in coords) {
          for (final ring in poly) {
            rings.add(_parseRing(ring));
          }
        }
      }
      boundaries.add(DistrictBoundary(name: name, rings: rings));
    }
    _cachedBoundaries = boundaries;
    return boundaries;
  }

  List<LatLng> _parseRing(List raw) {
    return raw.map<LatLng>((p) {
      final lng = (p[0] as num).toDouble();
      final lat = (p[1] as num).toDouble();
      return LatLng(lat, lng);
    }).toList();
  }

  Future<List<District>> loadPredictions({String? dekadDate}) async {
    debugPrint('[MapRepo] Fetching predictions for: ${dekadDate ?? "latest"}');
    final data = await _client.getDistrictsSummary(dekadDate: dekadDate);
    debugPrint('[MapRepo] Received ${data.length} districts');
    return data.map((d) {
      final tierStr = d['tier'] as String;
      final tier = switch (tierStr) {
        'HIGH' => RiskTier.high,
        'ELEVATED' => RiskTier.elevated,
        _ => RiskTier.low,
      };
      return District(
        id: d['district_id'] as String,
        name: d['district_name'] as String,
        riskTier: tier,
        probability: (d['probability'] as num).toDouble(),
        lastUpdated: DateTime.parse(d['dekad_date'] as String),
      );
    }).toList();
  }

  Future<DateTimeRange> getAvailableRange() async {
    final data = await _client.getAvailableDates();
    return DateTimeRange(
      start: DateTime.parse(data['min_date'] as String),
      end: DateTime.parse(data['max_date'] as String),
    );
  }
}
