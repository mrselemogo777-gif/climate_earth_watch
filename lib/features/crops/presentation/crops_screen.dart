import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../core/config/api_config.dart';
import '../../../core/design/tokens/colors.dart';
import '../../../core/design/tokens/spacing.dart';
import '../../forecast/data/district_prediction.dart';

class CropsScreen extends StatefulWidget {
  const CropsScreen({super.key});

  @override
  State<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends State<CropsScreen> {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 15),
  ));

  List<DistrictPrediction> _predictions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await _dio.get('/forecast/latest');
      final data = response.data as Map<String, dynamic>;
      final list = (data['predictions'] as List)
          .map((p) => DistrictPrediction.fromJson(p as Map<String, dynamic>))
          .toList();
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
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentCyan))
          : _error != null
              ? Center(child: Text('Error: $_error', style: const TextStyle(color: AppColors.riskHigh)))
              : RefreshIndicator(
                  onRefresh: _fetch,
                  color: AppColors.accentCyan,
                  backgroundColor: AppColors.surface,
                  child: _buildContent(),
                ),
    );
  }

  Widget _buildContent() {
    // Sort by most urgent planting readiness first
    final sorted = List<DistrictPrediction>.from(_predictions)
      ..sort((a, b) {
        final priority = {
          PlantingReadiness.delay: 0,
          PlantingReadiness.marginal: 1,
          PlantingReadiness.favorable: 2,
          PlantingReadiness.unknown: 3,
        };
        return (priority[a.plantingReadiness] ?? 4)
            .compareTo(priority[b.plantingReadiness] ?? 4);
      });

    final delay = sorted.where((p) => p.plantingReadiness == PlantingReadiness.delay).length;
    final marginal = sorted.where((p) => p.plantingReadiness == PlantingReadiness.marginal).length;
    final favorable = sorted.where((p) => p.plantingReadiness == PlantingReadiness.favorable).length;

    return ListView(
      padding: EdgeInsets.zero,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        // Header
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
                      color: const Color(0xFFFFB300),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: const Color(0xFFFFB300).withValues(alpha: 0.6), blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('ARABLE FARMING',
                      style: TextStyle(color: Color(0xFFFFB300), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
                ],
              ),
              const SizedBox(height: 12),
              const Text('Crops & Planting',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 4),
              Text('Planting readiness by district based on current soil moisture',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11)),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary cards
              Row(
                children: [
                  Expanded(child: _summaryCard('DELAY', delay, AppColors.riskHigh, Icons.block)),
                  const SizedBox(width: 8),
                  Expanded(child: _summaryCard('MARGINAL', marginal, AppColors.riskElevated, Icons.warning_amber)),
                  const SizedBox(width: 8),
                  Expanded(child: _summaryCard('FAVORABLE', favorable, AppColors.riskLow, Icons.check_circle)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Planting readiness list
              const Text('PLANTING READINESS',
                  style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              Text('Ranked by urgency · 10-day rainfall vs. drought tier',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
              const SizedBox(height: AppSpacing.md),
              ...sorted.map((p) => _buildCropCard(p)),
              const SizedBox(height: AppSpacing.lg),

              // Crop-specific guidance
              const Text('CROP SELECTION GUIDE',
                  style: TextStyle(color: AppColors.accentCyan, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 4),
              Text('Recommended crops by rainfall condition',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10)),
              const SizedBox(height: AppSpacing.md),
              _cropGuide('Segaolane Sorghum', 'Drought-tolerant, 90–120 day maturity, reliable in marginal rainfall (400–600mm)', 'Deep taproot, handles dry spells'),
              _cropGuide('Pearl Millet', 'Most drought-hardy cereal, 60–90 days, tolerates marginal and low rainfall', 'Fastest to maturity, fails-safe'),
              _cropGuide('Cowpeas', 'Nitrogen-fixing legume, 60–80 days, excellent in mixed cropping', 'Improves soil for next season'),
              _cropGuide('White Maize', 'Requires 500–800mm rainfall, 120–140 days', 'Only viable in FAVORABLE districts'),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, int count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text('$count',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color, height: 1, fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: color, letterSpacing: 1.0)),
        ],
      ),
    );
  }

  Widget _buildCropCard(DistrictPrediction p) {
    final readiness = p.plantingReadiness;
    final color = switch (readiness) {
      PlantingReadiness.delay => AppColors.riskHigh,
      PlantingReadiness.marginal => AppColors.riskElevated,
      PlantingReadiness.favorable => AppColors.riskLow,
      PlantingReadiness.unknown => AppColors.riskUnknown,
    };
    final label = switch (readiness) {
      PlantingReadiness.delay => 'DELAY PLANTING',
      PlantingReadiness.marginal => 'MARGINAL WINDOW',
      PlantingReadiness.favorable => 'FAVORABLE',
      PlantingReadiness.unknown => 'NO DATA',
    };
    final recommended = switch (readiness) {
      PlantingReadiness.delay => 'Wait for soaking rain (≥20mm). No planting recommended.',
      PlantingReadiness.marginal => 'Segaolane sorghum or pearl millet. Staggered planting with moisture-conservation tillage.',
      PlantingReadiness.favorable => 'Sorghum, cowpeas, millet, and short-season maize all viable.',
      PlantingReadiness.unknown => 'Insufficient data.',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4, height: 36,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.district,
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(label,
                          style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                    ),
                  ],
                ),
              ),
              if (p.rfh != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${p.rfh!.toStringAsFixed(0)} mm',
                        style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()])),
                    Text('10-day rain',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 9)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, size: 12, color: AppColors.accentTeal),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  p.r1q != null
                      ? '1-month rainfall: ${p.r1q!.toStringAsFixed(0)}% of normal'
                      : 'Rainfall anomaly unavailable',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            recommended,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _cropGuide(String name, String description, String advantage) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(description, style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 11, height: 1.4)),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.check_circle_outline, size: 11, color: AppColors.accentTeal),
              const SizedBox(width: 4),
              Expanded(
                child: Text(advantage,
                    style: TextStyle(color: AppColors.accentTeal.withValues(alpha: 0.9), fontSize: 10, fontStyle: FontStyle.italic)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
