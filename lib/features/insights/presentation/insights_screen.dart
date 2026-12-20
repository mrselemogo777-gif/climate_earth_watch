import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:dio/dio.dart';
import '../../../core/config/api_config.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../../reports/presentation/reports_screen.dart';
import 'feedback_screen.dart';
import 'solar_calculator_screen.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _selectedPill = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(gradient: AppColors.heroGradient),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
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
                    const Text('INSIGHTS',
                        style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Food Security · Analytics · Reports · Feedback',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1.2)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
            color: AppColors.primaryDeep,
            child: Row(
              children: [
                _buildPill(0, 'FOOD SECURITY'),
                const SizedBox(width: 8),
                _buildPill(1, 'ANALYTICS'),
                const SizedBox(width: 8),
                _buildPill(2, 'REPORTS'),
                const SizedBox(width: 8),
                _buildPill(3, 'ENERGY'),
                const SizedBox(width: 8),
                if (Hive.box('profile').get('role') == 'officer' || Hive.box('profile').get('role') == 'farmer') ...[
                  _buildPill(4, 'FEEDBACK'),
                ],
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedPill,
              children: const [
                _FoodSecurityView(),
                AnalyticsScreen(),
                ReportsScreen(),
                SolarCalculatorScreen(),
                FeedbackScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPill(int index, String label) {
    final isSelected = _selectedPill == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPill = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accentCyan : AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.accentCyan : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primaryDeep : Colors.white.withValues(alpha: 0.7),
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FoodSecurityView extends StatefulWidget {
  const _FoodSecurityView();

  @override
  State<_FoodSecurityView> createState() => _FoodSecurityViewState();
}

class _FoodSecurityViewState extends State<_FoodSecurityView> {
  bool _loading = true;
  int _droughtDistricts = 0;
  int _pastureDistricts = 0;
  int _soilMoistureDistricts = 0;
  String? _foodError;

  @override
  void initState() {
    super.initState();
    _fetchFoodStatus();
  }

  Future<void> _fetchFoodStatus() async {
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
      
      final forecastRes = await dio.get('/forecast/latest');
      final preds = forecastRes.data['predictions'] as List;
      
      int drought = 0;
      int pasture = 0;
      int soil = 0;
      
      for (var p in preds) {
        if (p['tier'] == 'HIGH') drought++;
        final ndvi = (p['ndvi_viq'] as num?)?.toDouble() ?? 100.0;
        if (ndvi < 80) pasture++;
        final smStatus = (p['soil_moisture_status'] ?? '').toString().toUpperCase();
        if (smStatus == 'DRY') soil++;
      }

      setState(() {
        _droughtDistricts = drought;
        _pastureDistricts = pasture;
        _soilMoistureDistricts = soil;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _foodError = 'No internet connection. Connect to Wi-Fi or mobile data to sync live satellite data.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accentCyan));
    }
    if (_foodError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.signal_wifi_off, color: AppColors.accentCyan, size: 48),
              const SizedBox(height: 16),
              const Text('No internet connection', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_foodError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() { _loading = true; _foodError = null; });
                  _fetchFoodStatus();
                },
                icon: const Icon(Icons.refresh, color: AppColors.primaryDeep),
                label: const Text('Retry', style: TextStyle(color: AppColors.primaryDeep, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentCyan),
              ),
            ],
          ),
        ),
      );
    }

    final bool isFoodCrisis = _droughtDistricts >= 3 || _pastureDistricts >= 5;
    final bool isWaterStress = _soilMoistureDistricts >= 7;
    final bool isAllClear = _droughtDistricts == 0 && _pastureDistricts == 0 && _soilMoistureDistricts == 0;
    final Color statusColor = isFoodCrisis ? AppColors.riskHigh : isWaterStress ? AppColors.riskElevated : AppColors.riskLow;
    final String statusTitle = isFoodCrisis ? 'FOOD PRODUCTION AT RISK' : isWaterStress ? 'FOOD PRODUCTION STABLE — WATER STRESS WATCH' : isAllClear ? 'FOOD PRODUCTION STABLE' : 'FOOD PRODUCTION STABLE';
    final String statusSubtitle = isFoodCrisis
        ? 'Multiple districts are showing crop or pasture failure. Immediate intervention required.'
        : isWaterStress
            ? 'Rainfall and pasture are normal. Soil moisture is dry in $_soilMoistureDistricts of 10 districts — monitor crops for moisture stress.'
            : isAllClear
                ? 'Rainfall, pasture, and soil moisture are all within normal ranges.'
                : 'Rainfall and pasture are normal. Monitor soil moisture closely.';

    String cropLabel = _droughtDistricts == 0 ? 'None' : '$_droughtDistricts of 10 districts';
    String pastureLabel = _pastureDistricts == 0 ? 'None' : '$_pastureDistricts of 10 districts';
    String waterLabel = _soilMoistureDistricts == 0 ? 'None' : '$_soilMoistureDistricts of 10 districts';

    Color cropColor = _droughtDistricts >= 3 ? AppColors.riskHigh : _droughtDistricts >= 1 ? AppColors.riskElevated : AppColors.riskLow;
    Color pastureColor = _pastureDistricts >= 5 ? AppColors.riskHigh : _pastureDistricts >= 1 ? AppColors.riskElevated : AppColors.riskLow;
    Color waterColor = _soilMoistureDistricts >= 7 ? AppColors.riskElevated : _soilMoistureDistricts >= 1 ? AppColors.riskLow : AppColors.riskLow;

    return Container(
      color: AppColors.primaryDeep,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('NATIONAL FOOD SECURITY STATUS', style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor),
            ),
            child: Column(
              children: [
                Icon(isFoodCrisis ? Icons.warning_amber_rounded : isWaterStress ? Icons.visibility : Icons.check_circle_outline, color: statusColor, size: 40),
                const SizedBox(height: 12),
                Text(
                  statusTitle,
                  style: TextStyle(color: statusColor, fontSize: 16, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  statusSubtitle,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text('FOOD PRODUCTION INDICATORS', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              _indicatorCard('Crop Failure', cropLabel, 'Rainfall-based drought (seasonal)', cropColor),
              const SizedBox(width: 12),
              _indicatorCard('Pasture Failure', pastureLabel, 'Threshold: NDVI < 80% of normal', pastureColor),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _indicatorCard('Water Stress', waterLabel, 'Soil moisture dry', waterColor),
              const SizedBox(width: 12),
              _indicatorCard('Data Source', 'CHIRPS + Sentinel-2', 'ERA5-Land', Colors.white54),
            ],
          ),
          const SizedBox(height: 24),

          const Text('AGRO-CLIMATIC DRIVERS', style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          _factorRow('Rainfall & Drought', 'CHIRPS satellite rainfall vs. baseline', '$_droughtDistricts / 10 districts in drought', _droughtDistricts >= 3 ? AppColors.riskHigh : AppColors.riskLow),
          _factorRow('Pasture & Grazing', 'Sentinel-2 NDVI vegetation health', '$_pastureDistricts / 10 districts below normal', _pastureDistricts >= 5 ? AppColors.riskHigh : AppColors.riskLow),
          _factorRow('Soil Moisture', 'ERA5-Land root-zone water', '$_soilMoistureDistricts / 10 districts dry', _soilMoistureDistricts >= 7 ? AppColors.riskElevated : AppColors.riskLow),
          _factorRow('Data Coverage', 'Satellite pipeline for all 10 districts', '10 / 10 districts reporting', AppColors.riskLow),

          const SizedBox(height: 16),
          Text('Note: Crop Failure reflects seasonal rainfall-based drought, not current root-zone moisture. Food security also depends on economic access, food prices, imports, and stability — not shown here.', style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 10)),
          const SizedBox(height: 4),
          Text('Source: CHIRPS rainfall, Sentinel-2 NDVI, ERA5-Land soil moisture.', style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 10)),
        ],
      ),
    );
  }

  Widget _factorRow(String title, String source, String status, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(source, style: const TextStyle(color: Colors.white54, fontSize: 9)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _indicatorCard(String title, String value, String subtitle, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}
