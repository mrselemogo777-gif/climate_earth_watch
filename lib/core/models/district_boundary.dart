import 'package:latlong2/latlong.dart';

class DistrictBoundary {
  final String name;
  final List<List<LatLng>> rings;
  const DistrictBoundary({required this.name, required this.rings});
}
