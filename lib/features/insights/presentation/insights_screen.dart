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
  List<dynamic> _alerts = [];

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  Future<void> _fetchAlerts() async {
    try {
      final dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
      final res = await dio.get('/forecast/latest');
      final preds = res.data['predictions'] as List;
      
      final alerts = preds.where((p) {
        final tier = (p['tier'] ?? 'LOW').toString().toUpperCase();
        final ndvi = (p['ndvi_viq'] as num?)?.toDouble() ?? 100.0;
        return tier == 'HIGH' || tier == 'ELEVATED' || ndvi < 90.0;
      }).toList();

      setState(() {
        _alerts = alerts;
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

    final hasAlerts = _alerts.isNotEmpty;

    return Container(
      color: AppColors.primaryDeep,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 200,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: hasAlerts ? AppColors.riskHigh.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.1), 
                    width: 1
                  ),
                  image: const DecorationImage(
                    image: AssetImage('assets/images/foodsecurity.jpeg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Text(
                hasAlerts ? 'Food Security: ${_alerts.length} Alerts' : 'Food Security: All Clear',
                style: TextStyle(
                  color: hasAlerts ? AppColors.riskHigh : Colors.white, 
                  fontSize: 16, 
                  fontWeight: FontWeight.w700
                )
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                hasAlerts 
                  ? 'Priority districts detected due to high drought risk or dry pasture conditions.'
                  : 'No districts currently flagged as PRIORITY. Priority alerts appear here when HIGH rainfall risk coincides with dry pasture.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11, height: 1.5),
              ),
              if (hasAlerts) ...[
                const SizedBox(height: 24),
                ..._alerts.map((a) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.riskHigh.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.riskHigh.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: AppColors.riskHigh, size: 16),
                      const SizedBox(width: 8),
                      Text(a['district'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text('NDVI: ${(a['ndvi_viq'] as num?)?.toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                    ],
                  ),
                ))
              ]
            ],
          ),
        ),
      ),
    );
  }
}
