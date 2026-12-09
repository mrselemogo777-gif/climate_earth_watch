import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../../../core/config/api_config.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';
import '../data/district_prediction.dart';
import 'widgets/food_security_banner.dart';
import 'widgets/district_prediction_card.dart';

class LiveMonitorScreen extends StatefulWidget {
  const LiveMonitorScreen({super.key});

  @override
  State<LiveMonitorScreen> createState() => _LiveMonitorScreenState();
}

class _LiveMonitorScreenState extends State<LiveMonitorScreen> {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
  ));

  Map<String, dynamic>? _latest;
  bool _loading = true;
  String? _error;

  List<Map<String, dynamic>> _boundaries = [];

  // Form State
  String? _selectedDistrict;
  int? _selectedYear;
  String? _selectedDekad;
  String? _latestDekad;
  Map<String, dynamic>? _result;
  bool _formLoading = false;
  String? _formError;
  LatLng? _classifiedPin;

  final List<int> _years = List.generate(2026 - 1981 + 1, (i) => 1981 + i);
  final List<String> _districts = [
    'CENTRAL', 'CHOBE', 'GHANZI', 'KGALAGADI', 'KGATLENG',
    'KWENENG', 'NORTH EAST', 'NORTH WEST', 'SOUTH EAST', 'SOUTHERN',
  ];

  final Map<String, LatLng> _districtCentroids = {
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
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait([_fetch(), _loadMap()]);
  }

  Future<void> _fetch() async {
    try {
      final response = await _dio.get('/forecast/latest');
      setState(() {
        _latest = response.data as Map<String, dynamic>;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _loadMap() async {
    try {
      final raw = await rootBundle.loadString('assets/geojson/botswana_districts.geojson');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final features = json['features'] as List;
      final boundaries = <Map<String, dynamic>>[];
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
        boundaries.add({'name': name.toUpperCase(), 'rings': rings});
      }
      setState(() => _boundaries = boundaries);
    } catch (e) {}
  }

  List<LatLng> _parseRing(List raw) {
    return raw.map<LatLng>((p) => LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble())).toList();
  }

  bool _isRural(String name) => _districts.contains(name);

  Color _districtColor(String name) {
    if (_latest == null) return AppColors.riskUnknown;
    final predictions = _latest!['predictions'] as List;
    final pred = predictions.firstWhere(
      (p) => (p['district'] as String).toUpperCase() == name,
      orElse: () => null,
    );
    if (pred == null) return AppColors.riskUnknown.withValues(alpha: 0.4);
    final tier = pred['tier'] as String;
    return switch (tier) {
      'HIGH' => AppColors.riskHigh.withValues(alpha: 0.75),
      'ELEVATED' => AppColors.riskElevated.withValues(alpha: 0.75),
      _ => AppColors.riskLow.withValues(alpha: 0.75),
    };
  }

  List<String> _getDekads(int year) {
    final dekads = <String>[];
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    for (int month = 1; month <= 12; month++) {
      for (int day in [1, 11, 21]) {
        final d = '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
        // Hard stop: never show a date in the future
        if (d.compareTo(todayStr) > 0) {
          return dekads;
        }
        dekads.add(d);
      }
    }
    return dekads;
  }

  Future<void> _classify() async {
    if (_selectedDistrict == null || _selectedDekad == null) return;
    setState(() {
      _formLoading = true;
      _formError = null;
      _result = null;
      _classifiedPin = null;
    });
    try {
      final response = await _dio.post('/predict', data: {
        'district': _selectedDistrict,
        'year': _selectedYear,
        'dekad': _selectedDekad,
      });
      setState(() {
        _result = response.data as Map<String, dynamic>;
        _classifiedPin = _districtCentroids[_selectedDistrict];
        
        // Save the context to Hive so the Crops tab can read it
        if (_result != null && _result!['tier'] != null) {
          final box = Hive.box('profile');
          box.put('last_tier', _result!['tier']);
          box.put('last_district', _selectedDistrict);
          box.put('last_dekad', _selectedDekad);
        }
      });
    } catch (e) {
      setState(() => _formError = e.toString());
    } finally {
      setState(() => _formLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentCyan))
          : _error != null
              ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off, color: AppColors.riskHigh, size: 48),
                    const SizedBox(height: 16),
                    const Text('Connection interrupted', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('The emulator lost connection to the live satellite server.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 13)),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() { _loading = true; _error = null; });
                        _fetchLatestDekad();
    _fetch();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Connection'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentCyan,
                        foregroundColor: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                ),
              ),
            )
              : ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildHeader(),
                    _buildMap(),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildClassifyForm(),
                          if (_result != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            _buildResultCard(),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          _buildRiskDistribution(),
                          const SizedBox(height: AppSpacing.lg),
                          _buildDistrictList(),
                          const SizedBox(height: AppSpacing.lg),
                          _buildUpdateSchedule(),
                          const SizedBox(height: AppSpacing.md),
                          _buildDisclaimer(),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8, height: 8,
                decoration: BoxDecoration(
                  color: AppColors.accentCyan,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.accentCyan.withValues(alpha: 0.6), blurRadius: 8)],
                ),
              ),
              const SizedBox(width: 8),
              const Text('LIVE MONITOR',
                  style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  await context.push('/profile');
                  setState(() {}); // refresh avatar after returning
                },
                child: Builder(builder: (context) {
                  final box = Hive.box('profile');
                  final photoPath = box.get('photo_path') as String?;
                  return Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: photoPath == null ? AppColors.accentGradient : null,
                      color: photoPath != null ? AppColors.surface : null,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: ClipOval(
                      child: photoPath != null
                          ? Image.file(File(photoPath), fit: BoxFit.cover, width: 32, height: 32)
                          : const Icon(Icons.person, size: 20, color: AppColors.primaryDeep),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Botswana Climate Earth Watch',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
          if (_latest != null) ...[
            const SizedBox(height: 4),
            Text(
              'Dekad ${_latest!['dekad']}  ·  ${_latest!['predictions'].length} districts',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMap() {
    return SizedBox(
      height: 260,
      child: _boundaries.isEmpty
          ? Container(color: AppColors.surface)
          : Stack(
              children: [
                FlutterMap(
                  options: const MapOptions(
                    initialCenter: LatLng(-22.3, 24.7),
                    initialZoom: 5.5,
                    minZoom: 4,
                    maxZoom: 10,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'bw.climateearthwatch.app',
                    ),
                    ..._boundaries
                        .where((b) => _isRural(b['name'] as String))
                        .map((b) => PolygonLayer(
                              polygons: (b['rings'] as List<List<LatLng>>).map((ring) => Polygon(
                                    points: ring,
                                    color: _districtColor(b['name'] as String),
                                    borderColor: Colors.black87,
                                    borderStrokeWidth: 1.2,
                                  )).toList(),
                            )),
                    if (_classifiedPin != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _classifiedPin!,
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  bottom: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _legendDot(AppColors.riskHigh, 'HIGH'),
                        const SizedBox(width: 8),
                        _legendDot(AppColors.riskElevated, 'ELEVATED'),
                        const SizedBox(width: 8),
                        _legendDot(AppColors.riskLow, 'LOW'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildClassifyForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('HISTORICAL QUERY',
            style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        const SizedBox(height: 4),
        Text('Classify any district for any dekad since 1981',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          initialValue: _selectedDistrict,
          dropdownColor: AppColors.surface,
          decoration: _inputDecoration('District'),
          items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(color: Colors.white)))).toList(),
          onChanged: (v) => setState(() {
            _selectedDistrict = v;
            _selectedDekad = null;
            _result = null;
            _classifiedPin = null;
          }),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _selectedYear,
                dropdownColor: AppColors.surface,
                decoration: _inputDecoration('Year'),
                items: _years.map((y) => DropdownMenuItem(value: y, child: Text('$y', style: const TextStyle(color: Colors.white)))).toList(),
                onChanged: (v) => setState(() {
                  _selectedYear = v;
                  _selectedDekad = null;
                  _result = null;
                  _classifiedPin = null;
                }),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _selectedDekad,
                dropdownColor: AppColors.surface,
                decoration: _inputDecoration('Dekad'),
                items: _selectedYear == null
                    ? []
                    : _getDekads(_selectedYear!).map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(color: Colors.white)))).toList(),
                onChanged: (v) => setState(() => _selectedDekad = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: (_selectedDistrict == null || _selectedDekad == null || _formLoading) ? null : _classify,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accentCyan,
            foregroundColor: AppColors.primaryDeep,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: _formLoading
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryDeep))
              : const Text('CLASSIFY DEKAD', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.0)),
        ),
        if (_formError != null) ...[
          const SizedBox(height: 8),
          Text('Error: $_formError', style: const TextStyle(color: AppColors.riskHigh, fontSize: 11)),
        ],
      ],
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accentCyan),
      ),
    );
  }

  Widget _buildResultCard() {
    final tier = _result!['tier'] as String;
    final probability = (_result!['probability'] as num).toDouble();
    final lagRatio = _result!['lagged_3mo_ratio'];
    final color = tier == 'HIGH'
        ? AppColors.riskHigh
        : tier == 'ELEVATED'
            ? AppColors.riskElevated
            : AppColors.riskLow;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                tier == 'HIGH' ? Icons.warning_amber_rounded
                    : tier == 'ELEVATED' ? Icons.trending_up
                    : Icons.check_circle_outline,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(tier, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
              const Spacer(),
              Text('${(probability * 100).toStringAsFixed(1)}%',
                  style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900, fontFeatures: const [FontFeature.tabularFigures()])),
            ],
          ),
          if (lagRatio != null) ...[
            const SizedBox(height: 8),
            Text(
              'Lagged 3-month rainfall: ${(lagRatio * 100).toStringAsFixed(0)}% of normal',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11),
            ),
          ],
          const SizedBox(height: 8),
          Text('Human review required before action.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildRiskDistribution() {
    final predictions = _latest!['predictions'] as List;
    final high = predictions.where((p) => p['tier'] == 'HIGH').length;
    final elevated = predictions.where((p) => p['tier'] == 'ELEVATED').length;
    final low = predictions.where((p) => p['tier'] == 'LOW').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CURRENT RISK DISTRIBUTION',
            style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _riskCard('HIGH', high, AppColors.riskHigh, Icons.warning_amber_rounded)),
            const SizedBox(width: 8),
            Expanded(child: _riskCard('ELEVATED', elevated, AppColors.riskElevated, Icons.trending_up)),
            const SizedBox(width: 8),
            Expanded(child: _riskCard('LOW', low, AppColors.riskLow, Icons.check_circle_outline)),
          ],
        ),
      ],
    );
  }

  Widget _riskCard(String label, int count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text('$count', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color, height: 1, fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: color, letterSpacing: 1.0)),
        ],
      ),
    );
  }

  Widget _buildDistrictList() {
    final raw = _latest!['predictions'] as List;
    final predictions = raw
        .map((p) => DistrictPrediction.fromJson(p as Map<String, dynamic>))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('FOOD SECURITY',
            style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        const SizedBox(height: 8),
        FoodSecurityBanner(predictions: predictions),
        const SizedBox(height: AppSpacing.lg),
        const Text('DISTRICT STATUS',
            style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        const SizedBox(height: 8),
        ...predictions.map((p) => DistrictPredictionCard(prediction: p)),
      ],
    );
  }

  Widget _buildUpdateSchedule() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.sync, size: 14, color: AppColors.accentTeal),
              const SizedBox(width: 6),
              const Text('UPDATE SCHEDULE',
                  style: TextStyle(color: AppColors.accentTeal, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'CHIRPS v2 refreshes on the 2nd, 12th, and 22nd of each month. GitHub Actions pipeline runs daily at 08:00 UTC.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11, height: 1.5),
          ),
          if (_latest != null) ...[
            const SizedBox(height: 8),
            Text(
              'Generated: ${_latest!['generated_at'].toString().split('.').first.replaceAll('T', ' ')} UTC',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 10, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.riskElevated.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.riskElevated.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 14, color: AppColors.riskElevated),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Live nowcast of current drought status. Not a forecast. Human review required before action.',
              style: TextStyle(color: AppColors.riskElevated.withValues(alpha: 0.9), fontSize: 10, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }


  Future<void> _fetchLatestDekad() async {
    try {
      final res = await _dio.get('/forecast/latest');
      final list = res.data['predictions'] as List;
      if (list.isNotEmpty) {
        setState(() {
          _latestDekad = list.first['dekad'] as String;
          // Auto-select it
          if (_selectedDekad == null) {
            _selectedDekad = _latestDekad;
            _selectedYear = int.tryParse(_latestDekad!.split('-').first);
            _selectedDistrict ??= 'CENTRAL';
          }
        });
      }
    } catch (e) {
      debugPrint('Could not fetch latest dekad: $e');
    }
  }

}