import 'package:flutter/material.dart';
import '../../../core/widgets/offline_aware_scaffold.dart';
import 'package:dio/dio.dart';
import '../../../core/config/api_config.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../forecast/data/district_prediction.dart';
import '../../../services/advisory_engine.dart';

class LivestockScreen extends StatefulWidget {
  const LivestockScreen({super.key});

  @override
  State<LivestockScreen> createState() => _LivestockScreenState();
}

class _LivestockScreenState extends State<LivestockScreen> {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 60),
  ));

  List<DistrictPrediction> _predictions = [];
  bool _loading = true;
  String? _error;
  double? _maxThi;
  int _fireCount = 0;
  Map<String, int> _firesByDistrict = {};
  String _lastSyncTime = '';
  double _fireCo2 = 0.0;
  String _fireBreakdown = '';

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final response = await _dio.get('/forecast/latest');
      final data = response.data as Map<String, dynamic>;
      final list = (data['predictions'] as List)
          .map((p) => DistrictPrediction.fromJson(p as Map<String, dynamic>))
          .toList();
      // Fetch the merged forecast to check for heat stress
      try {
        final fRes = await _dio.get('/forecast/rainfall/merged');
        final fData = fRes.data['data'] as List;
        if (fData.isNotEmpty) {
          final maxThi = fData.map((e) => (e['max_thi'] as num?)?.toDouble() ?? 0.0).reduce((a, b) => a > b ? a : b);
          setState(() => _maxThi = maxThi);
        }
      } catch (e) {
        debugPrint('Heat stress fetch failed: $e');
      }

      // Fetch active fires from NASA FIRMS
      try {
        final fireRes = await _dio.get('/fires');
        final Map<String, dynamic> byDistrict = fireRes.data['fires_by_district'] ?? {};
        final sortedDistricts = byDistrict.entries.toList()..sort((a, b) => (b.value as int).compareTo(a.value as int));
        final breakdown = sortedDistricts.map((e) => '${e.key} (${e.value})').join(', ');
        
        final now = DateTime.now().toUtc();
        final timeStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} UTC';

        setState(() {
          _fireCount = fireRes.data['count'] ?? 0;
          _fireCo2 = (fireRes.data['estimated_co2_tonnes'] as num?)?.toDouble() ?? 0.0;
          _fireBreakdown = breakdown;
          _firesByDistrict = Map<String, int>.from(fireRes.data['fires_by_district'] ?? {});
          _lastSyncTime = timeStr;
        });
      } catch (e) {
        debugPrint('Fire fetch failed: $e');
      }

      setState(() {
        _predictions = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return OfflineAwareScaffold(
      backgroundColor: AppColors.primaryDeep,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentCyan))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.signal_wifi_off, color: AppColors.accentCyan, size: 48),
                        const SizedBox(height: 16),
                        const Text('No internet connection', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text('Connect to Wi-Fi or mobile data to sync live satellite data. Your cached data will update automatically when you are back online.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() { _loading = true; _error = null; });
                            _fetch();
                          },
                          icon: const Icon(Icons.refresh, color: AppColors.primaryDeep),
                          label: const Text('Retry', style: TextStyle(color: AppColors.primaryDeep, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCyan),
                        ),
                      ],
                    ),
                  ),
                )
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    final sorted = List<DistrictPrediction>.from(_predictions)
      ..sort((a, b) {
        final aViq = a.ndviViq ?? 100;
        final bViq = b.ndviViq ?? 100;
        return aViq.compareTo(bViq);
      });

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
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
                      color: AppColors.riskLow,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: AppColors.riskLow.withValues(alpha: 0.6), blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('LIVESTOCK & RANGELAND',
                      style: TextStyle(color: AppColors.riskLow, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Rangeland & Environmental Health',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.riskLow.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.riskLow.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6, height: 6,
                      decoration: const BoxDecoration(color: AppColors.riskLow, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'LIVE · NASA & ECMWF · Last Sync: $_lastSyncTime',
                      style: const TextStyle(color: AppColors.riskLow, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text('WFP NDVI pasture health, grazing condition, and borehole advisories',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Hero image: cattle on the rangeland
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/cattle_grazing.jpeg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.primaryDeep.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.riskLow.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'BOTSWANA CATTLE POST',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Rangeland health drives livestock decisions',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // UNIFIED COMMAND CENTER
              if ((_maxThi != null && _maxThi! >= 79.0) || _fireCount > 0) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.riskHigh.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.riskHigh),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, color: AppColors.riskHigh, size: 24),
                          SizedBox(width: 8),
                          Text("CRITICAL RANGELAND CONDITIONS", style: TextStyle(color: AppColors.riskHigh, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_maxThi != null && _maxThi! >= 79.0) ...[
                        Text("• SEVERE HEAT STRESS: THI ${_maxThi!.toStringAsFixed(1)} (Danger Zone)", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        const Text("Provide shade and water for livestock. Advise public to stay hydrated.", style: TextStyle(color: Colors.white70, fontSize: 11)),
                        const SizedBox(height: 12),
                      ],
                      if (_fireCount > 0) ...[
                        Text("• $_fireCount ACTIVE THERMAL ANOMALIES", style: const TextStyle(color: AppColors.riskHigh, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text("Estimated carbon release: $_fireCo2 tonnes CO₂ (IPCC Tier-1). Active in: $_fireBreakdown", style: const TextStyle(color: Colors.white70, fontSize: 11)),
                        const SizedBox(height: 8),
                        const Text("Source: NASA FIRMS NOAA-20 (24h). Thermal anomalies may include agricultural burns or industrial heat. Polygon-filtered to Botswana.", style: TextStyle(color: Colors.white38, fontSize: 9)),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset("assets/images/veldfire.jpeg", height: 100, width: double.infinity, fit: BoxFit.cover),
                        ),
                      ],
                    ],
                  ),
                ),
              ] else ...[
                Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.riskLow.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.riskLow.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: AppColors.riskLow, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text("All Clear: No severe heat stress or active veld fires detected.", style: TextStyle(color: AppColors.riskLow, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ],

              const Text('PASTURE HEALTH',
                  style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              Text('Sorted by driest pasture first · NDVI anomaly vs. historical average',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
              const SizedBox(height: AppSpacing.md),
              ...sorted.map((p) => _buildPastureCard(p)),
              
              // Footer Image
              const SizedBox(height: 24),
              Container(
                height: 180,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/cattle_drink.jpeg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        AppColors.primaryDeep.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.bottomLeft,
                  child: const Text(
                    'Rangeland water sources sustain livestock',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
// ACTION CARD: Link to Solar Calculator
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.accentCyan.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.solar_power, color: AppColors.accentCyan, size: 20),
                        SizedBox(width: 8),
                        Text('Secure Your Water Supply', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('When pans and rivers dry up, a solar borehole pump can secure water for your herd. Size yours now.', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Tap Insights -> ENERGY to size your solar pump.')),
                          );
                        },
                        icon: const Icon(Icons.calculate, size: 16, color: AppColors.primaryDeep),
                        label: const Text('Open Solar Calculator', style: TextStyle(color: AppColors.primaryDeep, fontWeight: FontWeight.bold, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentCyan,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPastureCard(DistrictPrediction p) {
    final viq = p.ndviViq;
    final vim = p.ndviVim;

    final pastureColor = viq == null
        ? AppColors.riskUnknown
        : viq > 110
            ? AppColors.riskLow
            : viq >= 90
                ? AppColors.riskElevated
                : AppColors.riskHigh;

    final pastureLabel = viq == null
        ? 'NO DATA'
        : viq > 110
            ? 'GREENER'
            : viq >= 90
                ? 'NORMAL'
                : 'DRY';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pastureColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(p.district,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: pastureColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(pastureLabel,
                    style: TextStyle(color: pastureColor, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.grass, size: 14, color: AppColors.accentTeal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  viq != null ? 'Pasture: ${viq.toStringAsFixed(0)}% of average' : 'No vegetation data',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 12),
                ),
              ),
              if (vim != null)
                Text('NDVI ${vim.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10, fontFeatures: const [FontFeature.tabularFigures()])),
            ],
          ),
          if (viq != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (viq / 200).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation(pastureColor),
              ),
            ),
          ],
          if (p.ndviDate != null) ...[
            const SizedBox(height: 8),
            Text('Vegetation observed: ${p.ndviDate}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 9)),
          ],
        ],
      ),
    );
  }


  Widget _buildAdvisoryBanner(DistrictPrediction worstDistrict) {
    final advisory = generateLivestockAdvisory({
      'tier': worstDistrict.tier.name.toUpperCase(),
      'ndvi_viq': worstDistrict.ndviViq,
      'soil_moisture_status': worstDistrict.soilMoistureStatus,
    });

    final color = switch (advisory.level) {
      AdvisoryLevel.critical => AppColors.riskHigh,
      AdvisoryLevel.warning => AppColors.riskHigh,
      AdvisoryLevel.watch => AppColors.riskElevated,
      AdvisoryLevel.normal => AppColors.riskLow,
    };

    final icon = switch (advisory.level) {
      AdvisoryLevel.critical => Icons.warning_amber_rounded,
      AdvisoryLevel.warning => Icons.warning_rounded,
      AdvisoryLevel.watch => Icons.visibility,
      AdvisoryLevel.normal => Icons.check_circle_outline,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                advisory.title,
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            advisory.message,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
          ),
          const SizedBox(height: 12),
          ...advisory.actions.map((action) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                Expanded(
                  child: Text(action, style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildEmergencyAdvisory(String title, String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.riskHigh.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.riskHigh.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.riskHigh, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(color: AppColors.riskHigh, fontWeight: FontWeight.w800, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
        ],
      ),
    );
  }
}