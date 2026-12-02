import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../../core/models/district.dart';
import '../../../core/models/district_boundary.dart';
import '../../../core/network/api_client.dart';

class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  final ApiClient _client = ApiClient();

  // Map Data
  List<DistrictBoundary> _boundaries = [];
  Map<String, District> _predictions = {};
  bool _mapLoading = true;
  Key _mapKey = UniqueKey();

  // Form State
  String? _selectedDistrict;
  int? _selectedYear;
  String? _selectedDekad;
  Map<String, dynamic>? _result;
  bool _formLoading = false;
  String? _formError;

  final List<int> _years = List.generate(2026 - 1981 + 1, (i) => 1981 + i);
  final List<String> _districts = [
    'CENTRAL', 'CHOBE', 'GHANZI', 'KGALAGADI', 'KGATLENG',
    'KWENENG', 'NORTH EAST', 'NORTH WEST', 'SOUTH EAST', 'SOUTHERN',
  ];

  // Exact coordinates for the district pins
  final Map<String, LatLng> _districtCoords = {
    'CENTRAL': LatLng(-22.2332, 26.3485),
    'CHOBE': LatLng(-18.9234, 24.7543),
    'GHANZI': LatLng(-22.1534, 21.7180),
    'KGALAGADI': LatLng(-24.5236, 21.8738),
    'KGATLENG': LatLng(-24.3867, 26.2698),
    'KWENENG': LatLng(-23.9233, 25.4358),
    'NORTH EAST': LatLng(-20.9230, 27.4358),
    'NORTH WEST': LatLng(-19.5233, 22.9714),
    'SOUTH EAST': LatLng(-24.7236, 25.8714),
    'SOUTHERN': LatLng(-24.8879, 24.7686),
  };

  @override
  void initState() {
    super.initState();
    _loadMapData();
  }

  Future<void> _loadMapData() async {
    try {
      final raw = await rootBundle.loadString('assets/geojson/botswana_districts.geojson');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final features = json['features'] as List;
      final boundaries = <DistrictBoundary>[];
      for (final f in features) {
        final name = f['properties']['ADM1_EN'] as String;
        final geom = f['geometry'];
        final type = geom['type'] as String;
        final coords = geom['coordinates'];
        final rings = <List<LatLng>>[];
        if (type == 'Polygon') {
          for (final ring in coords) rings.add(_parseRing(ring));
        } else if (type == 'MultiPolygon') {
          for (final poly in coords) {
            for (final ring in poly) rings.add(_parseRing(ring));
          }
        }
        boundaries.add(DistrictBoundary(name: name, rings: rings));
      }

      final data = await _client.getLatestClassification();
      final map = <String, District>{};
      for (final d in data) {
        final tierStr = d['tier'] as String;
        final tier = switch (tierStr) {
          'HIGH' => RiskTier.high,
          'ELEVATED' => RiskTier.elevated,
          _ => RiskTier.low,
        };
        map[(d['district_name'] as String).toUpperCase()] = District(
          id: d['district_id'] as String,
          name: d['district_name'] as String,
          riskTier: tier,
          probability: (d['probability'] as num).toDouble(),
          lastUpdated: DateTime.now(),
        );
      }

      setState(() {
        _boundaries = boundaries;
        _predictions = map;
        _mapLoading = false;
      });
    } catch (e) {
      setState(() => _mapLoading = false);
    }
  }

  List<LatLng> _parseRing(List raw) {
    return raw.map<LatLng>((p) => LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble())).toList();
  }

  List<String> _getDekads(int year) {
    final dekads = <String>[];
    for (int month = 1; month <= 12; month++) {
      dekads.add('$year-${month.toString().padLeft(2, '0')}-01');
      dekads.add('$year-${month.toString().padLeft(2, '0')}-11');
      dekads.add('$year-${month.toString().padLeft(2, '0')}-21');
    }
    return dekads;
  }

  Future<void> _predict() async {
    if (_selectedDistrict == null || _selectedDekad == null) return;
    setState(() {
      _formLoading = true;
      _formError = null;
      _result = null;
    });
    try {
      final result = await _client.classify(
        district: _selectedDistrict!,
        dekadDate: _selectedDekad!,
      );
      setState(() {
        _result = result;
        _mapKey = UniqueKey(); // Force map rebuild so the pin updates instantly
      });
    } catch (e) {
      setState(() => _formError = e.toString());
    } finally {
      setState(() => _formLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Determine pin color based on result
    Color pinColor = Colors.grey;
    if (_result != null) {
      final tier = _result!['tier'] as String;
      pinColor = tier == 'HIGH' ? AppColors.riskHigh 
                : tier == 'ELEVATED' ? AppColors.riskElevated 
                : AppColors.riskLow;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Live Drought Classifier')),
      body: Column(
        children: [
          // --- TOP HALF: MAP WITH PIN ---
          Expanded(
            flex: 40,
            child: _mapLoading
                ? const Center(child: CircularProgressIndicator())
                : FlutterMap(
                    key: _mapKey,
                    options: const MapOptions(
                      initialCenter: LatLng(-22.3, 24.7),
                      initialZoom: 5.8,
                      minZoom: 4,
                      maxZoom: 10,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'bw.climateearthwatch.app',
                      ),
                      // Show district borders (no fill)
                      PolygonLayer(
                        polygons: [
                          ..._boundaries.expand((b) => b.rings.map((ring) => Polygon(
                                points: ring,
                                color: Colors.transparent,
                                borderColor: Colors.black54,
                                borderStrokeWidth: 1.5,
                              ))),
                        ],
                      ),
                      // Show pin ONLY when classified
                      if (_selectedDistrict != null && _result != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: _districtCoords[_selectedDistrict!] ?? const LatLng(-22.3285, 24.6842),
                              width: 50,
                              height: 50,
                              child: Icon(
                                Icons.location_on,
                                color: pinColor,
                                size: 50,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
          ),
          
          // --- BOTTOM HALF: FORM ---
          Expanded(
            flex: 60,
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.2))),
              ),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text('Query the Model', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.sm),
                  
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDistrict,
                    decoration: const InputDecoration(labelText: 'District', border: OutlineInputBorder(), isDense: true),
                    items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                    onChanged: (v) => setState(() {
                      _selectedDistrict = v;
                      _selectedDekad = null;
                      _result = null;
                      _mapKey = UniqueKey();
                    }),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: _selectedYear,
                          decoration: const InputDecoration(labelText: 'Year', border: OutlineInputBorder(), isDense: true),
                          items: _years.map((y) => DropdownMenuItem(value: y, child: Text('$y'))).toList(),
                          onChanged: (v) => setState(() {
                            _selectedYear = v;
                            _selectedDekad = null;
                            _result = null;
                            _mapKey = UniqueKey();
                          }),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedDekad,
                          decoration: const InputDecoration(labelText: 'Dekad', border: OutlineInputBorder(), isDense: true),
                          items: _selectedYear == null
                              ? []
                              : _getDekads(_selectedYear!).map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                          onChanged: (v) => setState(() => _selectedDekad = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  FilledButton(
                    onPressed: (_selectedDistrict == null || _selectedDekad == null || _formLoading) ? null : _predict,
                    child: _formLoading 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Classify this dekad'),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  if (_formError != null)
                    Text('Error: $_formError', style: TextStyle(color: theme.colorScheme.error)),
                    
                  if (_result != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _result!['tier'] == 'HIGH' ? '🔴 HIGH CONFIDENCE' :
                            _result!['tier'] == 'ELEVATED' ? '🟡 ELEVATED RISK' : '🟢 LOW RISK',
                            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text('Probability: ${((_result!['probability'] as num) * 100).toStringAsFixed(1)}%', style: theme.textTheme.bodyLarge),
                          Text('Lagged 3-month ratio: ${_result!['lagged_3mo_ratio']}', style: theme.textTheme.bodyMedium),
                          const SizedBox(height: AppSpacing.md),
                          Text('Human review required before action.', style: theme.textTheme.labelSmall),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
