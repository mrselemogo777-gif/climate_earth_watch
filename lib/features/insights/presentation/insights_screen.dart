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
                if (Hive.box('profile').get('role') == 'officer') ...[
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
  int _highRiskDistricts = 0;
  int _heatStressDistricts = 0;
  int _fireCount = 0;
  double _co2Tonnes = 0.0;
  List<String> _criticalDistricts = [];

  @override
  void initState() {
    super.initState();
    _fetchNationalStatus();
  }

  Future<void> _fetchNationalStatus() async {
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
      
      // 1. Fetch ML Drought Risk
      final forecastRes = await dio.get('/forecast/latest');
      final preds = forecastRes.data['predictions'] as List;
      int high = 0;
      List<String> critical = [];
      for (var p in preds) {
        if (p['tier'] == 'HIGH') {
          high++;
          critical.add(p['district']);
        }
      }

      // 2. Fetch THI Heat Stress
      final thiRes = await dio.get('/forecast/rainfall/merged');
      final thiData = thiRes.data['data'] as List;
      int heatStress = 0;
      List<Map<String, dynamic>> heatDistricts = [];
      for (var d in thiData) {
        final thi = (d['max_thi'] as num?)?.toDouble() ?? 0.0;
        if (thi >= 79.0) {
          heatStress++;
          heatDistricts.add({'district': d['district'], 'thi': thi});
        }
      }

      // 3. Fetch Fires
      final fireRes = await dio.get('/fires');
      final fires = fireRes.data['count'] as int? ?? 0;
      final co2 = (fireRes.data['estimated_co2_tonnes'] as num?)?.toDouble() ?? 0.0;

      // 4. Sort heat districts and pick top 3 for the critical list
      heatDistricts.sort((a, b) => (b['thi'] as double).compareTo(a['thi'] as double));
      if (critical.isEmpty) {
        for (var i = 0; i < heatDistricts.length && i < 3; i++) {
          critical.add('${heatDistricts[i]['district']} (THI ${(heatDistricts[i]['thi'] as double).toStringAsFixed(1)})');
        }
      }

      setState(() {
        _highRiskDistricts = high;
        _criticalDistricts = critical;
        _heatStressDistricts = heatStress;
        _fireCount = fires;
        _co2Tonnes = co2;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.accentCyan));
    }

    // 3-Tier Compound Risk Logic
    final bool hasDrought = _highRiskDistricts > 0;
    final bool hasHeat = _heatStressDistricts >= 5; // 5+ districts in heat danger
    final bool hasFires = _fireCount >= 10; // 10+ active fires
    
    final int activeThreats = (hasDrought ? 1 : 0) + (hasHeat ? 1 : 0) + (hasFires ? 1 : 0);
    
    final String statusLevel = activeThreats >= 2 ? 'CRISIS' : activeThreats == 1 ? 'ADVISORY' : 'NORMAL';
    final Color statusColor = statusLevel == 'CRISIS' ? AppColors.riskHigh : statusLevel == 'ADVISORY' ? AppColors.riskElevated : AppColors.riskLow;
    final String statusTitle = statusLevel == 'CRISIS' ? 'COMPOUND AGRICULTURAL CRISIS' : statusLevel == 'ADVISORY' ? 'ELEVATED AGRICULTURAL ADVISORY' : 'NORMAL — NO IMMEDIATE THREAT';
    final String statusSubtitle = statusLevel == 'CRISIS' ? 'Multiple threats overlapping. Immediate intervention required.' : statusLevel == 'ADVISORY' ? 'Seasonal heat stress active. Monitor crops and livestock closely.' : 'All 10 districts within safe seasonal thresholds.';
    final bool isNationalCrisis = activeThreats >= 1;

    return Container(
      color: AppColors.primaryDeep,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('NATIONAL RISK SUMMARY', style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          const SizedBox(height: 16),

          // Status Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor),
            ),
            child: Column(
              children: [
                Icon(
                  statusLevel == 'CRISIS' ? Icons.warning_amber_rounded : statusLevel == 'ADVISORY' ? Icons.visibility : Icons.check_circle_outline, 
                  color: statusColor, size: 40),
                const SizedBox(height: 12),
                Text(
                  statusTitle,
                  style: TextStyle(color: statusColor, fontSize: 14, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  statusSubtitle,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Metrics Grid
          const Text('THREAT BREAKDOWN', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              _metricCard('Drought (ML)', '$_highRiskDistricts / 10', 'Districts HIGH', AppColors.riskHigh),
              const SizedBox(width: 12),
              _metricCard('Heat Stress', '$_heatStressDistricts / 10', 'THI > 79', AppColors.riskElevated),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _metricCard('Veld Fires', '$_fireCount', 'Active anomalies', AppColors.riskHigh),
              const SizedBox(width: 12),
              _metricCard('Carbon Release', '${_co2Tonnes.toStringAsFixed(0)}t', 'CO₂ (IPCC)', AppColors.accentCyan),
            ],
          ),
          const SizedBox(height: 24),

          // Critical Districts List
          if (_criticalDistricts.isNotEmpty) ...[
            const Text('DISTRICTS REQUIRING INTERVENTION', style: TextStyle(color: AppColors.riskHigh, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._criticalDistricts.map((d) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.riskHigh.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.riskHigh.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.riskHigh, size: 16),
                  const SizedBox(width: 8),
                  Text(d, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  const Text('TOP THREAT DISTRICT', style: TextStyle(color: AppColors.riskHigh, fontSize: 9, fontWeight: FontWeight.w800)),
                ],
              ),
            )),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text('No severe drought detected. Top heat-stressed districts shown below.', style: TextStyle(color: Colors.white54, fontSize: 12)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metricCard(String title, String value, String subtitle, Color color) {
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
            Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 9)),
          ],
        ),
      ),
    );
  }
}
