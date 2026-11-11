import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/design/tokens/colors.dart';
import '../../../../core/models/district.dart';

class DistrictPolygonLayer extends StatelessWidget {
  final List<List<LatLng>> rings;
  final String districtName;
  final District? prediction;
  final VoidCallback? onTap;
  final int version;

  const DistrictPolygonLayer({
    super.key,
    required this.rings,
    required this.districtName,
    required this.prediction,
    this.onTap,
    this.version = 0,
  });

  Color _fillColor() {
    if (prediction == null) return Colors.grey.shade400.withValues(alpha: 0.30);
    return switch (prediction!.riskTier) {
      RiskTier.high => AppColors.riskHigh.withValues(alpha: 0.55),
      RiskTier.elevated => AppColors.riskElevated.withValues(alpha: 0.55),
      RiskTier.low => AppColors.riskLow.withValues(alpha: 0.55),
    };
  }

  Color _borderColor() {
    if (prediction == null) return Colors.grey.shade600;
    return switch (prediction!.riskTier) {
      RiskTier.high => AppColors.riskHigh,
      RiskTier.elevated => AppColors.riskElevated,
      RiskTier.low => AppColors.riskLow,
    };
  }

  @override
  Widget build(BuildContext context) {
    // Build polygons with the current prediction's tier — Flutter will
    // rebuild when the parent BlocListener emits a new state.
    final polygons = rings
        .map((ring) => Polygon(
              points: ring,
              color: _fillColor(),
              borderColor: _borderColor(),
              borderStrokeWidth: 1.5,
            ))
        .toList();

    return PolygonLayer(
      key: ValueKey('layer-$districtName-$version-${prediction?.riskTier.name ?? "none"}'),
      polygons: polygons,
    );
  }
}
